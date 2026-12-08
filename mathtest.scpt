use AppleScript version "2.4"

on assertEqual(actualValue, expectedValue, testName)
    if actualValue is not expectedValue then
        error "Test failed: " & testName
    end if

    return "PASS: " & testName
end assertEqual

on assertApprox(actualValue, expectedValue, tolerance, testName)
    if actualValue < (expectedValue - tolerance) or ¬
        actualValue > (expectedValue + tolerance) then
        error "Test failed: " & testName
    end if

    return "PASS: " & testName
end assertApprox

on runMathTests(mathLibrary)
    set results to {}

    set resultValue to mathLibrary's factorial(5)
    set end of results to assertEqual(resultValue, 120, "Factorial 5")

    set resultValue to mathLibrary's factorial(0)
    set end of results to assertEqual(resultValue, 1, "Factorial 0")

    set resultValue to mathLibrary's areaOfCircle from 5
    set end of results to assertApprox(¬
        resultValue, 78.5398163397, 0.000001, "Circle area")

    set resultValue to mathLibrary's square(5)
    set end of results to assertEqual(resultValue, 25, "Square 5")

    set resultValue to mathLibrary's cube(3)
    set end of results to assertEqual(resultValue, 27, "Cube 3")

    return results
end runMathTests
