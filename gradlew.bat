@rem Gradle wrapper launcher for Windows
@rem If you don't have Gradle installed, download it from https://gradle.org/install/
@rem or use IDE (IntelliJ IDEA / Eclipse) to open the project and run "runClient".

if exist "%~dp0gradle\wrapper\gradle-wrapper.jar" (
    java -jar "%~dp0gradle\wrapper\gradle-wrapper.jar" %*
) else (
    echo Gradle wrapper JAR not found. Run: gradle wrapper
    echo Or open project in IntelliJ IDEA and use Run runClient.
    gradle %*
)
