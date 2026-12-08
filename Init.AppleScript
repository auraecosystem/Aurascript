use AppleScript version "2.4"

-- Load mathematical library
set mathLibrary to load script ¬
    (POSIX file "/path/to/MathLibrary.scpt")

-- Execute handlers
set circleArea to mathLibrary's areaOfCircle from 5
set factorialResult to mathLibrary's factorial(5)
set squareResult to mathLibrary's square(5)

return {circleArea, factorialResult, squareResult}
