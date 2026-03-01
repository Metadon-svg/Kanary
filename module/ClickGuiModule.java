package module;

import core.ClientMain;
import enums.Category;
import gui.ClickGuiScreen;
import net.minecraft.client.MinecraftClient;
import module.PanicModule;
import org.apache.logging.log4j.LogManager;
import setting.BooleanSetting;

public class ClickGuiModule extends Module {
   private final BooleanSetting blurGuiSetting = new BooleanSetting("Блюр GUI", "Размытие фона при открытом ClickGUI", true);
   private final BooleanSetting blurCustomInventorySetting = new BooleanSetting("Блюр кастом инв", "Размытие фона в кастомном инвентаре", true);

   public ClickGuiModule() {
      super("СлискГуи", "Открыть/закрыть меню", Category.CLIENT);
      this.keyBindSetting.setDefaultKeyCode(344);
      this.keyBindSetting.setKeyCode(344);
      this.addSettings(this.blurGuiSetting, this.blurCustomInventorySetting);
   }

   public void a() {
      if (this.keyBindSetting.getKeyCode() == -1) {
         this.keyBindSetting.setKeyCode(344);
      }
   }

   @Override
   public void toggle() {
      var mm = ClientMain.getInstance().getModuleManager();
      if (mm == null) return;
      PanicModule panic = mm.getModule(PanicModule.class);
      if (panic != null && panic.c()) return;
      MinecraftClient minecraftclient = MinecraftClient.getInstance();
      if (minecraftclient.currentScreen == null) {
         try {
            minecraftclient.setScreen(new ClickGuiScreen());
         } catch (Throwable t) {
            LogManager.getLogger(ClickGuiModule.class).error("Failed to open ClickGUI", t);
         }
      } else if (minecraftclient.currentScreen instanceof ClickGuiScreen) {
         minecraftclient.setScreen(null);
      }
   }

   @Override
   public void onEnable() {
   }

   @Override
   public void onDisable() {
   }

   public BooleanSetting b() {
      return this.blurGuiSetting;
   }

   public BooleanSetting c() {
      return this.blurCustomInventorySetting;
   }
}
