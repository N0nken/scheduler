from ortools.sat.python import cp_model


class Shift:
    def __init__(self, start: float, end: float, duration: float = -1):
        self.start = start
        self.end = end
        
        if duration == -1:
            self.duration = abs(end - start)
        else:
            self.duration = duration


class M_Shift:
    def __init__(self, working_hours, duration, start, preference_offset, squared_duration):
        self.working_hours = working_hours
        self.duration = duration
        self.start = start
        self.preference_offset = preference_offset
        self.squared_duration = squared_duration


class Teacher:
    def __init__(self, name: str, preferences: list[int], employment_rate: float, working_days: list[bool], preference_importance: int = 1, day_length_importance: int = 1):
        self.name = name
        self.preferences = preferences
        self.employment_rate = employment_rate
        self.working_days = working_days
        self.preference_importance = preference_importance
        self.day_length_importance = day_length_importance


class M_Teacher:
    def __init__(self, src: Teacher):
        self.name = src.name
        self.preferences = src.preferences
        self.employment_rate = src.employment_rate
        self.working_days = src.working_days
        self.preference_importance = src.preference_importance
        self.day_length_importance = src.day_length_importance

        self.shifts = []
        self.total_work_time = None
        self.total_preference_offset = None
        self.total_day_lengths = None


class Result:
    def __init__(self):
        pass


# CONFIG
OPEN_HOURS = Shift(6.0, 18.0)
MAX_SHIFT_DURATION = 10


def solve(teachers: list[Teacher], teacher_densities: list[list[int]]):
    model = cp_model.CpModel()

    m_teachers = []
    
    for t, teacher in enumerate(teachers):
        prefix = f"teacher_{t}_"
        m_teacher = M_Teacher(teacher)

        for d, day in enumerate(m_teacher.working_days):
            if not day:
                continue

            shift = []
            for i in range(int(OPEN_HOURS.duration)):
                shift.append(model.new_bool_var(prefix + f"day_{d}_hour_{i}"))
            model.add_at_least_one(shift)

            for i in range(1, len(shift) - 1):
                model.add(shift[i] >= shift[i-1] + shift[i+1] - 1)

            shift_duration_var = model.new_int_var(0, int(OPEN_HOURS.duration), prefix + f"day_{d}_duration")
            model.add(shift_duration_var == sum(shift))
            model.add(shift_duration_var <= int(MAX_SHIFT_DURATION))

            start_var = model.new_int_var(0, int(OPEN_HOURS.duration - 1), prefix + f"day_{d}_start")

            end_var = model.new_int_var(0, int(OPEN_HOURS.duration), prefix + f"day_{d}_end")
            model.add(end_var == start_var + shift_duration_var)

            for i in range(len(shift)):
                before_start = model.new_bool_var(prefix + f"day_{d}_hour_{i}_before_start")
                after_end = model.new_bool_var(prefix + f"day_{d}_hour_{i}_after_end")

                model.add(i < start_var).only_enforce_if(before_start)
                model.add(i >= start_var).only_enforce_if(before_start.Not())

                model.add(i >= end_var).only_enforce_if(after_end)
                model.add(i < end_var).only_enforce_if(after_end.Not())

                model.add(shift[i] == 0).only_enforce_if(before_start)
                model.add(shift[i] == 0).only_enforce_if(after_end)

                model.add(shift[i] == 1).only_enforce_if(
                    [before_start.Not(), after_end.Not()]
                )

            preference_offset_var = model.new_int_var(0, int(OPEN_HOURS.duration), prefix + f"day_{d}_preference_offset")
            model.add_abs_equality(preference_offset_var, m_teacher.preferences[d] - start_var)

            squared_duration_var = model.new_int_var(0, int(OPEN_HOURS.duration ** 2), prefix + f"day_{d}_squared_duration")
            model.add_multiplication_equality(squared_duration_var, shift_duration_var, shift_duration_var)

            m_teacher.shifts.append(M_Shift(shift, shift_duration_var, start_var, preference_offset_var, squared_duration_var))

        teacher_total_work_time_var = model.new_int_var(int(40 * m_teacher.employment_rate), int(40 * m_teacher.employment_rate), prefix + "total_work_time")
        model.add(teacher_total_work_time_var == sum(shift.duration for shift in m_teacher.shifts))
        m_teacher.total_work_time = teacher_total_work_time_var

        # happiness is based off how many close preferences are matched
        total_preference_offset_var = model.new_int_var(0, 1000, prefix + "happiness")
        model.add(total_preference_offset_var == sum(m_teacher.shifts[d].preference_offset for d in range(len(m_teacher.working_days))))
        m_teacher.total_preference_offset = total_preference_offset_var

        total_day_lengths_var = model.new_int_var(0, 10000, prefix + "total_day_lengths")
        model.add(total_day_lengths_var == sum(shift.squared_duration for shift in m_teacher.shifts))
        m_teacher.total_day_lengths = total_day_lengths_var

        m_teachers.append(m_teacher)

    # base rule
    for day, densities in enumerate(teacher_densities):
        prefix = f"day_{day}_"

        for hour, density in enumerate(densities):
            nr_active_teachers_var = model.new_int_var(0, 100, prefix + "number_of_active_teachers")
            model.add(nr_active_teachers_var == sum(m_teacher.shifts[day].working_hours[hour] for m_teacher in m_teachers))
            model.add(nr_active_teachers_var >= density)
    

    model.minimize(
        sum(teacher.total_preference_offset * teacher.preference_importance for teacher in m_teachers) + 
        sum(teacher.total_day_lengths * teacher.day_length_importance for teacher in m_teachers))

    solver = cp_model.CpSolver()
    solver.parameters.max_time_in_seconds = float(10.0)
    status = solver.solve(model)

    if status == cp_model.OPTIMAL or status == cp_model.FEASIBLE:
        print(status)

        for teacher in m_teachers:
            print(teacher.name)

            for d, day in enumerate(teacher.shifts):
                printable_day = []
                for hour in day.working_hours:
                    printable_day.append(solver.value(hour))
                print(f"Day {d}:", printable_day)
    else:
        print(status)

teachers = [
    Teacher("Teacher_0", [0, 0, 0, 0, 0], 1.0, [True, True, True, True, True]),
    Teacher("Teacher_1", [1, 1, 1, 1, 1], 1.0, [True, True, True, True, True]),
    Teacher("Teacher_2", [2, 2, 2, 2, 2], 0.75, [True, True, True, True, True]),
    Teacher("Teacher_3", [3, 3, 3, 3, 3], 0.5, [True, True, True, True, True]),
    Teacher("Teacher_4", [4, 4, 4, 4, 4], 1.0, [True, True, True, True, True])
]

teacher_densities = [
    [1, 2, 3, 3, 3, 3, 3, 3, 2, 2, 1],
    [1, 2, 3, 3, 3, 3, 3, 3, 2, 2, 1],
    [1, 2, 3, 3, 3, 3, 3, 3, 2, 2, 1],
    [1, 2, 3, 3, 3, 3, 3, 3, 2, 2, 1],
    [1, 2, 3, 3, 3, 3, 3, 3, 2, 2, 1]
]

solve(teachers, teacher_densities)