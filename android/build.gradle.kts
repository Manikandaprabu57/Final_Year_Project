allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    // Only redirect build dir for subprojects that share the same root drive
    // as the main project. External plugins (from Pub cache on C:\) must keep
    // their own build dirs to avoid "different roots" Gradle errors.
    val projectRoot = rootProject.projectDir.toPath().root
    val subprojectRoot = project.projectDir.toPath().root
    if (projectRoot == subprojectRoot) {
        val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
        project.layout.buildDirectory.value(newSubprojectBuildDir)
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
