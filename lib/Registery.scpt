
use AppleScript version "2.4"

property libraryRegistry : {}

on registerLibrary(libraryName, libraryObject)
    if libraryName is "" then
        error "Library name cannot be empty."
    end if

    repeat with entry in libraryRegistry
        if (name of contents of entry) is libraryName then
            error "Library already registered: " & libraryName
        end if
    end repeat

    set registryEntry to {
        name:libraryName,
        scriptObject:libraryObject
    }

    set end of libraryRegistry to registryEntry
    return true
end registerLibrary

on getLibrary(libraryName)
    repeat with entry in libraryRegistry
        set currentEntry to contents of entry

        if name of currentEntry is libraryName then
            return scriptObject of currentEntry
        end if
    end repeat

    error "Library not found: " & libraryName
end getLibrary

on listLibraries()
    set libraryNames to {}

    repeat with entry in libraryRegistry
        set end of libraryNames to name of contents of entry
    end repeat

    return libraryNames
end listLibraries
