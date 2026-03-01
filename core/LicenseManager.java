package core;

import a.Loader;
import com.google.gson.Gson;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.locks.ReadWriteLock;
import java.util.concurrent.locks.ReentrantReadWriteLock;

public class LicenseManager {
   private static final ReadWriteLock lock = new ReentrantReadWriteLock();
   private static Set<Integer> allowedModuleIds = new HashSet<Integer>();
   private static String userGroup = "";
   private static Map<String, Boolean> permissions = new HashMap<String, Boolean>();
   private static final Gson gson = new Gson();
   private static String[] LgJcyqU7BAWXtgvv = new String[4];

   public static Set<Integer> a() {
      return new HashSet<Integer>(allowedModuleIds);
   }

   public static boolean b() {
      return true;
   }

   public static boolean f(String s) {
      return true;
   }

   static {
      Loader.init(LicenseManager.class);
   }

   public static void guard() {}
}
