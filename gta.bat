@echo off
start "" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command "$c=[IO.File]::ReadAllText('%~f0',[Text.Encoding]::UTF8); iex $c.Substring($c.IndexOf('#'+'PS#')+4)"
exit /b
#PS#
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Windows.Forms,System.Drawing -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Text;
using System.Threading;
using System.Runtime.InteropServices;
using System.Windows.Forms;

public static class Prank {
    public const string Phrase = "Высуньте жопу в окно и покажите скачаный макс!";
    public const string Password = "2710";
    public const int MaxMinutes = 30;
    static Process sp;
    static volatile bool stop = false;
    [DllImport("user32.dll")]
    static extern short GetAsyncKeyState(int vKey);
    public static bool ExitHotkeyPressed() {
        return (GetAsyncKeyState(0xA4) & 0x8000) != 0 &&
               (GetAsyncKeyState(0xA1) & 0x8000) != 0;
    }

    public static void Go() {
        Application.EnableVisualStyles();
        Overlay ov = new Overlay();
        Bar bar = new Bar();
        Thread t = new Thread(SpeakLoop);
        t.IsBackground = true;
        t.Start();
        ov.Show();
        bar.Show();
        System.Windows.Forms.Timer hotkey = new System.Windows.Forms.Timer();
        hotkey.Interval = 50;
        hotkey.Tick += delegate {
            if (ExitHotkeyPressed()) Quit();
        };
        hotkey.Start();
        Application.Run(ov);
    }

    static void SpeakLoop() {
        string ps = "Add-Type -AssemblyName System.Speech;" +
            "$s=New-Object System.Speech.Synthesis.SpeechSynthesizer;" +
            "$v=$s.GetInstalledVoices()|?{$_.VoiceInfo.Culture.Name -like 'ru*'}|select -first 1;" +
            "if($v){$s.SelectVoice($v.VoiceInfo.Name)};" +
            "$s.Speak('" + Phrase + "')";
        string enc = Convert.ToBase64String(Encoding.Unicode.GetBytes(ps));
        while (!stop) {
            try {
                ProcessStartInfo psi = new ProcessStartInfo("powershell", "-NoProfile -EncodedCommand " + enc);
                psi.CreateNoWindow = true;
                psi.UseShellExecute = false;
                sp = Process.Start(psi);
                sp.WaitForExit();
            } catch { return; }
            Thread.Sleep(2000);
        }
    }

    public static void Quit() {
        stop = true;
        try { if (sp != null && !sp.HasExited) sp.Kill(); } catch { }
        Environment.Exit(0);
    }
}

public class Roach {
    public float x, y, a, v, s, t;
    public int pause;
}

public class Overlay : Form {
    List<Roach> rs = new List<Roach>();
    Random rnd = new Random();
    System.Windows.Forms.Timer tm = new System.Windows.Forms.Timer();
    Pen legPen = new Pen(Color.FromArgb(42, 21, 7), 2f);
    Pen antPen = new Pen(Color.FromArgb(42, 21, 7), 1f);
    Brush bodyB = new SolidBrush(Color.FromArgb(74, 35, 10));
    Brush wingB = new SolidBrush(Color.FromArgb(107, 52, 16));
    Brush headB = new SolidBrush(Color.FromArgb(46, 21, 8));

    protected override CreateParams CreateParams {
        get {
            CreateParams cp = base.CreateParams;
            cp.ExStyle |= 0x80000 | 0x20 | 0x80;
            return cp;
        }
    }
    protected override bool ShowWithoutActivation { get { return true; } }

    public Overlay() {
        FormBorderStyle = FormBorderStyle.None;
        ShowInTaskbar = false;
        TopMost = true;
        StartPosition = FormStartPosition.Manual;
        Bounds = Screen.PrimaryScreen.Bounds;
        BackColor = Color.FromArgb(1, 1, 1);
        TransparencyKey = BackColor;
        DoubleBuffered = true;
        int W = Bounds.Width, H = Bounds.Height;
        for (int i = 0; i < 25; i++) {
            Roach r = new Roach();
            r.x = (float)rnd.NextDouble() * W;
            r.y = (float)rnd.NextDouble() * H;
            r.a = (float)(rnd.NextDouble() * Math.PI * 2);
            r.v = 3 + (float)rnd.NextDouble() * 5;
            r.s = 0.9f + (float)rnd.NextDouble() * 0.7f;
            r.t = (float)rnd.NextDouble() * 10;
            rs.Add(r);
        }
        tm.Interval = 33;
        tm.Tick += delegate { Step(); Invalidate(); };
        tm.Start();
        System.Windows.Forms.Timer die = new System.Windows.Forms.Timer();
        die.Interval = Prank.MaxMinutes * 60 * 1000;
        die.Tick += delegate { Prank.Quit(); };
        die.Start();
    }

    void Step() {
        int W = Bounds.Width, H = Bounds.Height;
        foreach (Roach r in rs) {
            r.t += 0.6f;
            if (r.pause > 0) { r.pause--; continue; }
            if (rnd.NextDouble() < 0.01) r.pause = rnd.Next(5, 25);
            r.a += (float)(rnd.NextDouble() * 0.5 - 0.25);
            r.x += (float)Math.Cos(r.a) * r.v;
            r.y += (float)Math.Sin(r.a) * r.v;
            if (r.x < 0 || r.x > W) { r.a = (float)Math.PI - r.a; r.x = Math.Max(0, Math.Min(W, r.x)); }
            if (r.y < 0 || r.y > H) { r.a = -r.a; r.y = Math.Max(0, Math.Min(H, r.y)); }
        }
    }

    protected override void OnPaint(PaintEventArgs e) {
        Graphics g = e.Graphics;
        g.SmoothingMode = System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
        foreach (Roach r in rs) {
            g.ResetTransform();
            g.TranslateTransform(r.x, r.y);
            g.RotateTransform((float)(r.a * 180.0 / Math.PI));
            g.ScaleTransform(r.s, r.s);
            float sw = r.pause > 0 ? 0f : (float)Math.Sin(r.t);
            for (int i = 0; i < 3; i++) {
                float lx = -6 + i * 6;
                for (int side = -1; side <= 1; side += 2) {
                    float ph = sw * (((i + (side > 0 ? 1 : 0)) % 2 == 0) ? -1 : 1) * 5f;
                    g.DrawLines(legPen, new PointF[] {
                        new PointF(lx, side * 4),
                        new PointF(lx + ph, side * 13),
                        new PointF(lx + ph + (i - 1) * 3, side * 17) });
                }
            }
            for (int side = -1; side <= 1; side += 2) {
                g.DrawLines(antPen, new PointF[] {
                    new PointF(17, side * 2),
                    new PointF(27, side * (7 + sw * 3)),
                    new PointF(36, side * (12 + sw * 4)) });
            }
            g.FillEllipse(bodyB, -15, -8, 30, 16);
            g.FillEllipse(wingB, -13, -6, 24, 12);
            g.DrawLine(legPen, -12, 0, 10, 0);
            g.FillEllipse(headB, 11, -4.5f, 10, 9);
        }
        g.ResetTransform();
    }
}

public class Bar : Form {
    public Bar() {
        FormBorderStyle = FormBorderStyle.None;
        ShowInTaskbar = false;
        TopMost = true;
        StartPosition = FormStartPosition.Manual;
        Location = new Point(0, 0);
        Size = new Size(Screen.PrimaryScreen.Bounds.Width, 42);
        BackColor = Color.FromArgb(176, 0, 0);
        Label l = new Label();
        l.Text = "ДЕМО-ПРАНК | Выход: левый ALT + правый SHIFT";
        l.ForeColor = Color.White;
        l.Font = new Font("Arial", 16, FontStyle.Bold);
        l.AutoSize = true;
        l.Location = new Point(12, 7);
        Controls.Add(l);
        System.Windows.Forms.Timer k = new System.Windows.Forms.Timer();
        k.Interval = 1000;
        k.Tick += delegate { TopMost = true; BringToFront(); };
        k.Start();
    }
}
'@
[Prank]::Go() 