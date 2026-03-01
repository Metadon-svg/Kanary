package gui;

import gui.x;
import setting.Setting;

public class kjx {
   private final String eO;
   private final gui.Component anL;
   private final float rl;
   private final x WK;
   private final Setting ara;

   public kjx(String s, gui.Component component, float f, Setting setting) {
      this(s, component, f, component instanceof x ? (x)component : null, setting);
   }

   public kjx(String s, gui.Component component, float f, x x, Setting setting) {
      this.eO = s;
      this.anL = component;
      this.rl = f;
      this.WK = x;
      this.ara = setting;
   }

   public String a() {
      return this.eO;
   }

   public gui.Component b() {
      return this.anL;
   }

   public float c() {
      return this.rl;
   }

   public x d() {
      return this.WK;
   }

   public Setting e() {
      return this.ara;
   }
}
