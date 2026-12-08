use AppleScript version "2.4"

on loadLibrary(libraryPath)
    try
        set libraryFile to POSIX file libraryPath
        set libraryObject to load script libraryFile
        return libraryObject
    on error errorMessage number errorNumber
        error "Library loading failed: " & errorMessage number errorNumber
    end try
end loadLibrary
