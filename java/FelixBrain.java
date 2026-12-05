package frc.robot;

import java.io.File;
import java.io.IOException;
import java.util.Scanner;

/**
 * Loads a trained F.E.L.I.X.-format brain file (for example models/xrp_imitate.txt) and runs it.
 * Same math and number order as felix/src/mlp.cpp in the FELIX-AI repository.
 *
 * Use on a real XRP (WPILib Java), once per decision (every second loop = 25 times a second):
 *
 *   float[] obs = { ... the 8 values, same order and scale as _xrp_observation() in xrp_sim ... };
 *   float[] a = brain.act(obs);
 *   drive.arcadeDrive(a[0], -a[1], false);   // WPILib counts turns the other way and squares by default
 */
public class FelixBrain {
  private final int[] sizes;    // e.g. {8, 16, 16, 2}: inputs, two middle layers, outputs
  private final float[] p;      // all the trained numbers, in file order

  public FelixBrain(String path) throws IOException {
    try (Scanner s = new Scanner(new File(path))) {
      s.next(); s.next();                    // "felix-mlp 1"
      s.next(); int n = s.nextInt();         // "layers N"
      sizes = new int[n];
      for (int i = 0; i < n; i++) sizes[i] = s.nextInt();
      s.next(); s.next();                    // "activation tanh"
      s.next(); int count = s.nextInt();     // "params N"
      p = new float[count];
      for (int i = 0; i < count; i++) p[i] = Float.parseFloat(s.next());
    }
  }

  /** Sensor numbers in, decisions out (each between -1 and +1): [forward, turn]. */
  public float[] act(float[] x) {
    int w = 0;
    for (int l = 0; l + 1 < sizes.length; l++) {
      int in = sizes[l], out = sizes[l + 1], b = w + in * out;   // weights first, then biases
      float[] y = new float[out];
      for (int j = 0; j < out; j++) {
        float sum = p[b + j];
        for (int i = 0; i < in; i++) sum += p[w + j * in + i] * x[i];
        y[j] = (float) Math.tanh(sum);
      }
      w = b + out;
      x = y;
    }
    return x;
  }
}
