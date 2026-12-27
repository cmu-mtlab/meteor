import java.util.InputMismatchException;
import java.util.Locale;
import java.util.NoSuchElementException;

import edu.cmu.meteor.scorer.MeteorStats;

public class MeteorStatsTest {
	public static void main(String[] args) {
		String line = "3.0 4.0 1.0 1.0 2.0 2.0 1.0 1.0 "
				+ "0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 1.0 3.0 3.0";
		Locale original = Locale.getDefault();
		try {
			for (Locale locale : new Locale[] {Locale.US, Locale.GERMANY, Locale.FRANCE}) {
				Locale.setDefault(locale);
				MeteorStats stats = new MeteorStats("\t" + line.replace(" ", "  \t") + " ");
				if (!line.equals(stats.toString()) || stats.testTotalMatches != 3.0
						|| stats.referenceTotalMatches != 3.0)
					throw new AssertionError("Stats changed under " + locale);
			}
			try {
				new MeteorStats("invalid " + line);
				throw new AssertionError("Malformed token accepted");
			} catch (InputMismatchException expected) {
			}
			try {
				new MeteorStats("1.0");
				throw new AssertionError("Truncated stats accepted");
			} catch (NoSuchElementException expected) {
			}
		} finally {
			Locale.setDefault(original);
		}
	}
}
