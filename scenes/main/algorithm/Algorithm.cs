using Godot;
using System;
using System.Text.Json;
using Google.OrTools.Sat;
using System.Threading.Tasks;
using System.Linq;

public partial class Algorithm : Node
{
	class Shift
	{
		public int start;
		public int end;
		public int duration;

		public Shift(int startTime, int endTime, int length = -1)
		{
			start = startTime;
			end = endTime;

			if (length == -1)
			{
				duration = Math.Abs(startTime - endTime);
			}
			else
			{
				duration = length;
			}
		}
	}

	class M_Shift
	{
		public BoolVar[] workingHours;
		public IntVar duration;
		public IntVar start;
		public IntVar preferenceOffset;
		public IntVar squaredDuration;

		public M_Shift(BoolVar[] shifts, IntVar length, IntVar startHour, IntVar totalPreferenceOffset, IntVar totalSquaredDuration)
		{
			workingHours = shifts;
			duration = length;
			start = startHour;
			preferenceOffset = totalPreferenceOffset;
			squaredDuration = totalSquaredDuration;
		}
	}

	class Teacher
	{
		public string name { get; set; }
		public int[] preferences { get; set; }
		public float employmentRate { get; set; }
		public bool[] workingDays { get; set; }
		public int preferenceImportance { get; set; }
		public int dayLengthImportance { get; set; }
	}

	class M_Teacher
	{
		public string name;
		public int[] preferences;
		public float employmentRate;
		public bool[] workingDays;
		public int preferenceImportance;
		public int dayLengthImportance;
		public M_Shift[] shifts;
		public IntVar totalWorkTime;
		public IntVar totalPreferenceOffset;
		public IntVar totalDayLengths;

		public M_Teacher(Teacher src)
		{
			name = src.name;
			preferences = src.preferences;
			employmentRate = src.employmentRate;
			workingDays = src.workingDays;
			preferenceImportance = src.preferenceImportance;
			dayLengthImportance = src.dayLengthImportance;

			shifts = new M_Shift[workingDays.Length];
			totalWorkTime = null;
			totalPreferenceOffset = null;
			totalDayLengths = null;
		}
	}

	class AlgorithmArgument
	{
		public Teacher[] teachers { get; set; }
		public int[][] teacherDensities { get; set; }
	}

	class ResultTeacher
	{
		public string name { get; set; }
		public int[][] schedule { get; set; }

		public ResultTeacher(string teacherName, int[][] teacherSchedule)
		{
			name = teacherName;
			schedule = teacherSchedule;
		}
	}

	class AlgorithmResult
	{
		public bool status { get; set; } 
		public ResultTeacher[] teachers { get; set; }

		public AlgorithmResult(bool completed, ResultTeacher[] resultTeachers)
		{
			status = completed;
			teachers = resultTeachers;
		}
	}

	[Signal]
	public delegate void AlgorithmFinishedEventHandler(string resultJson);

	private string resultJson;

	private Shift OPEN_HOURS = new Shift(6, 18);
	private int MAX_SHIFT_DURATION = 10;

	public async void Solve(string paramJson)
	{
		resultJson = "";
		Task worker = Task.Run(() =>
		{
			AlgorithmArgument argument = JsonSerializer.Deserialize<AlgorithmArgument>(paramJson);

			CpModel model = new CpModel();

			M_Teacher[] mTeachers = new M_Teacher[argument.teachers.Length];
			for (int t = 0; t < mTeachers.Length; t++)
			{
				Teacher teacher = argument.teachers[t];
				string prefix = "teacher_" + Convert.ToString(t);
				M_Teacher mTeacher = new M_Teacher(teacher);

				for (int d = 0; d < mTeacher.workingDays.Length; d++)
				{
					bool day = mTeacher.workingDays[d];
					if (!day)
					{
						continue;
					}

					string dayPrefix = prefix + "day_" + Convert.ToString(d) + "_";

					BoolVar[] shift = new BoolVar[OPEN_HOURS.duration];
					for (int i = 0; i < shift.Length; i++)
					{
						shift[i] = model.NewBoolVar(dayPrefix + "hour_" + Convert.ToString(i));
					}
					model.AddAtLeastOne(shift);

					IntVar shiftDurationVar = model.NewIntVar(0, OPEN_HOURS.duration, dayPrefix + "duration");
					model.Add(shiftDurationVar == LinearExpr.Sum(shift));
					model.Add(shiftDurationVar <= MAX_SHIFT_DURATION);

					IntVar startVar = model.NewIntVar(0, OPEN_HOURS.duration - 1, dayPrefix + "start");
					
					IntVar endVar = model.NewIntVar(0, OPEN_HOURS.duration, dayPrefix + "end");
					model.Add(endVar == startVar + shiftDurationVar);

					for (int i = 0; i < shift.Length; i++)
					{
						string hourPrefix = dayPrefix + "hour_" + Convert.ToString(i) + "_";
						BoolVar beforeStart = model.NewBoolVar(hourPrefix + "before_start");
						BoolVar afterEnd = model.NewBoolVar(hourPrefix + "after_end");

						model.Add(i < startVar).OnlyEnforceIf(beforeStart);
						model.Add(i >= startVar).OnlyEnforceIf(beforeStart.Not());

						
						model.Add(i < endVar).OnlyEnforceIf(afterEnd.Not());
						model.Add(i >= endVar).OnlyEnforceIf(afterEnd);

						model.Add(shift[i] == 0).OnlyEnforceIf(beforeStart);
						model.Add(shift[i] == 0).OnlyEnforceIf(afterEnd);

						model.Add(shift[i] == 1).OnlyEnforceIf(
							[beforeStart.Not(), afterEnd.Not()]
						);
					}

					IntVar preferenceOffsetVar = model.NewIntVar(0, OPEN_HOURS.duration, dayPrefix + "preference_offset");
					model.AddAbsEquality(preferenceOffsetVar, mTeacher.preferences[d] - startVar);

					IntVar squaredDurationVar = model.NewIntVar(0, Convert.ToInt32(Math.Pow(OPEN_HOURS.duration, 2)), dayPrefix + "squared_duration");
					model.AddMultiplicationEquality(squaredDurationVar, shiftDurationVar, shiftDurationVar);

					mTeacher.shifts[d] = new M_Shift(shift, shiftDurationVar, startVar, preferenceOffsetVar, squaredDurationVar);
				}

				IntVar teacherTotalWorkTimeVar = model.NewIntVar(Convert.ToInt32(40 * mTeacher.employmentRate), Convert.ToInt32(40 * mTeacher.employmentRate), prefix + "total_work_time");
				model.Add(teacherTotalWorkTimeVar == LinearExpr.Sum(mTeacher.shifts.Select(shift => shift.duration)));
				mTeacher.totalWorkTime = teacherTotalWorkTimeVar;

				IntVar totalPreferenceOffsetVar = model.NewIntVar(0, 1000, prefix + "preference_offset");
				model.Add(totalPreferenceOffsetVar == LinearExpr.Sum(Enumerable.Range(0, mTeacher.workingDays.Length).Select(d => mTeacher.shifts[d].preferenceOffset)));
				mTeacher.totalPreferenceOffset = totalPreferenceOffsetVar;

				IntVar totalDayLengthsVar = model.NewIntVar(0, 10000, prefix + "total_day_lengths");
				model.Add(totalDayLengthsVar == LinearExpr.Sum(mTeacher.shifts.Select(shift => shift.squaredDuration)));
				mTeacher.totalDayLengths = totalDayLengthsVar;

				mTeachers[t] = mTeacher;
			}

			for (int d = 0; d < argument.teacherDensities.Length; d++)
			{
				string prefix = "day_" + Convert.ToString(d) + "_";
				int[] densities = argument.teacherDensities[d];

				for (int h = 0; h < densities.Length; h++)
				{
					int density = densities[h];
					IntVar nrOfActiveTeachersVar = model.NewIntVar(0, 100, prefix + "hour_" + Convert.ToString(h) + "_number_of_active_teachers");
					model.Add(nrOfActiveTeachersVar == LinearExpr.Sum(mTeachers.Select(mTeacher => mTeacher.shifts[d].workingHours[h])));
					model.Add(nrOfActiveTeachersVar >= density);
				}
			}

			model.Minimize(
				LinearExpr.Sum(mTeachers.Select(teacher => teacher.totalPreferenceOffset * teacher.preferenceImportance)) +
				LinearExpr.Sum(mTeachers.Select(teacher => teacher.totalDayLengths * teacher.dayLengthImportance))
			);

			CpSolver solver = new CpSolver();
			solver.StringParameters = "max_time_in_seconds:10.0";
			CpSolverStatus status = solver.Solve(model);

			if (status == CpSolverStatus.Feasible || status == CpSolverStatus.Optimal)
			{
				ResultTeacher[] resultTeachers = new ResultTeacher[mTeachers.Length];
				
				for (int t = 0; t < resultTeachers.Length; t++)
				{
					M_Teacher mTeacher = mTeachers[t];

					int[][] teacherSchedule = new int[mTeacher.shifts.Length][];
					for (int d = 0; d < mTeacher.shifts.Length; d++)
					{
						teacherSchedule[d] = new int[2];
						teacherSchedule[d][0] = Convert.ToInt32(solver.Value(mTeacher.shifts[d].start + OPEN_HOURS.start));
						teacherSchedule[d][1] = Convert.ToInt32(solver.Value(mTeacher.shifts[d].start) + solver.Value(mTeacher.shifts[d].duration) + OPEN_HOURS.start);
					}

					resultTeachers[t] = new ResultTeacher(mTeacher.name, teacherSchedule);
				}

				AlgorithmResult result = new AlgorithmResult(true, resultTeachers);
				string serializedResult = JsonSerializer.Serialize(result);
				resultJson = serializedResult;
			}
			else
			{
				AlgorithmResult result = new AlgorithmResult(true, new ResultTeacher[0]);
				string serializedResult = JsonSerializer.Serialize(result);
				resultJson = serializedResult;
			}
		});

		await worker;

		EmitSignal(SignalName.AlgorithmFinished, resultJson);
	}
}
