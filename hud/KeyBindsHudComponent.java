package hud;

import core.ClientMain;
import core.ModuleManager;
import enums.Category;
import java.util.HashSet;
import java.util.List;
import module.HudModule;
import module.Module;
import org.joml.Matrix4f;
import render.BuiltText;
import setting.GroupSetting;
import setting.KeyBindSetting;
import setting.Setting;

public class KeyBindsHudComponent extends ListHudComponent<ed> {
   private static final float uA = 20.0F;
   private static final float aqK = 20.0F;
   private static final float Id = 4.0F;
   private static final float KB = 13.0F;
   private static final float GJ = 31.0F;

   public KeyBindsHudComponent(float f, float f1) {
      super(f, f1, "КейБиндз", "KeyBinds", 20.0F, 31.0F);
   }

   @Override
   public boolean isAlwaysVisible() {
      return true;
   }

   @Override
   protected void b() {
      HashSet hashset = new HashSet();
      hashset.add("Аура_R");
      this.entryManager.a(hashset, s -> {
         String[] astring = s.split("_");
         String s1 = astring[0];
         String s2 = astring[1];
         return new ed(s1, null, s2, s);
      });
   }

   @Override
   protected void a() {
      ModuleManager modulemanager = ClientMain.getInstance().getModuleManager();
      HashSet hashset = new HashSet();
      HudModule hudmodule = ClientMain.getInstance().getModuleManager().<HudModule>getModule(HudModule.class);
      boolean flag = hudmodule == null || hudmodule.i().getValue();

      for (Module module : modulemanager.getEnabledModules()) {
         if (flag || !this.a(module)) {
            KeyBindSetting keybindsetting = this.b(module);
            if (keybindsetting != null && keybindsetting.getKeyCode() != -1) {
               String s2 = module.getName();
               int i = keybindsetting.getKeyCode();
               String s1 = s2;
               String s = s1 + "_" + i;
               hashset.add(s);
            }
         }
      }

      this.entryManager.a(hashset, s3 -> {
         String[] astring = s3.split("_");
         String s4 = astring[0];
         Module module1 = modulemanager.getEnabledModules().stream().filter(module2 -> {
            return module2.getName().equals(s4);
         }).findFirst().orElse(null);
         if (module1 != null) {
            KeyBindSetting keybindsetting1 = this.b(module1);
            if (keybindsetting1 != null) {
               return new ed(s4, keybindsetting1, s3);
            }
         }

         return null;
      });
   }

   private boolean a(Module module) {
      Category category = module.getCategory();
      return category == Category.RENDER || category == Category.VISUAL || category.isSubCategory() && category.getParent() == Category.VISUAL;
   }

   private KeyBindSetting b(Module module) {
      return this.c(module.getVisibleSettings());
   }

   private KeyBindSetting c(List<Setting> list) {
      for (Setting setting : list) {
         if (setting instanceof KeyBindSetting) {
            return (KeyBindSetting)setting;
         }

         if (setting instanceof GroupSetting groupsetting) {
            KeyBindSetting keybindsetting = this.c(groupsetting.getSettings());
            if (keybindsetting != null) {
               return keybindsetting;
            }
         }
      }

      return null;
   }

   protected void d(Matrix4f matrix4f, float f, float f1, ed ed, float f2, float f3) {
      if (!(f3 < 0.3F)) {
         this.drawTextWithFallback(matrix4f, this.Eb, ed.auh, f + 10.0F, f1 + (f2 - 13.0F) * 0.5F, 13.0F, hp, f3);
         String s = ed.Wf != null ? ed.Wf.getKeyName() : ed.adf;
         if (s != null && !s.isEmpty()) {
            float f4 = this.ew != null ? this.ew.c(s, 13.0F) : 0.0F;
            if (f4 <= 0.0F) f4 = 13.0F;
            float f5 = Math.max(20.0F, f4 + 8.0F);
            float f6 = f + this.width - 10.0F - f5;
            float f7 = f6 + (f5 - f4) * 0.5F;
            float f8 = f1 + (f2 - 13.0F) * 0.5F;
            this.drawTextWithFallback(matrix4f, this.ew, s, f7, f8 - 1.0F, 13.0F, Bz, f3);
         }
      }
   }
}
