plugins {
    kotlin("jvm") version "2.2.20"
}

repositories {
    mavenCentral()
}

val generatedSourceDir = providers.gradleProperty("generatedSourceDir")
    .orElse("../../../lib/native")

kotlin {
    sourceSets {
        main {
            kotlin.srcDir(generatedSourceDir.get())
        }
    }
}
