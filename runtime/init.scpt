use AppleScript version "2.4"

property runtimeName : "LMLM AppleScript Runtime"
property runtimeVersion : "1.0.0"

property mathLibrary : missing value

on initializeRuntime()
    try
        set loader to load script ¬
            (POSIX file "/path/to/LibraryLoader.scpt")

        set registry to load script ¬
            (POSIX file "/path/to/LibraryRegistry.scpt")

        set mathLibrary to loader's loadLibrary(¬
            "/path/to/MathLibrary.scpt")

        registry's registerLibrary("MathLibrary", mathLibrary)

        return {
            name:runtimeName,
            version:runtimeVersion,
            status:"initialized",
            libraries:registry's listLibraries()
        }

    on error errorMessage number errorNumber
        error "Runtime initialization failed: " & errorMessage ¬
            number errorNumber
    end try
end initializeRuntime

return initializeRuntime()
