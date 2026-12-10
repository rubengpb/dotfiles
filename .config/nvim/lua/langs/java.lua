-- Java: jdtls (Eclipse), which also formats. Needs a JDK (javac):
-- java-25-openjdk-devel; sdkman manages other versions per project.
-- jdtls comes from setup/steps/70-languages.sh (Eclipse milestones, in
-- ~/.local/bin), not Mason: Mason's registry pins snapshots Eclipse deletes.
return {
  parsers = { "java" },
  servers = { jdtls = {} },
}
