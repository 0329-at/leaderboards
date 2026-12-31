plugins {
    kotlin("jvm") version "[2.5,2.5.19]"
    kotlin("plugin.serialization") version "[2.5,2.5.19]"
    application
}

repositories { mavenCentral() }

dependencies {
    implementation("com.jsoizo:kotlin-csv:[2.1,2.99]")
    implementation("org.jetbrains.kotlinx:kotlinx-serialization-json:[1.13,1.13.99]")
    testImplementation(kotlin("test"))
}

application { mainClass = "MainKt" }

sourceSets.test { kotlin.srcDir("tests") }

tasks.test { useJUnitPlatform() }
