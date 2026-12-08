use AppleScript version "2.4"
use scripting additions

-- ==========================================
-- AppleScript Runtime Initialization
-- File: Init.scpt
-- ==========================================

property runtimeName : "AppleScript Runtime"
property runtimeVersion : "1.0.0"
property runtimeInitialized : false

on initializeRuntime()
    try
        set runtimeInitialized to true

        return {
            runtimeName:runtimeName,
            version:runtimeVersion,
            initialized:runtimeInitialized,
            status:"ready"
        }
    on error errorMessage number errorNumber
        set runtimeInitialized to false
        error errorMessage number errorNumber
    end try
end initializeRuntime

return initializeRuntime()
