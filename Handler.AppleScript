use AppleScript version "2.4"

on invokeMathHandler(mathLibrary, handlerName, argumentsList)
    if handlerName is "areaOfCircle" then
        return mathLibrary's areaOfCircle from ¬
            (item 1 of argumentsList)

    else if handlerName is "factorial" then
        return mathLibrary's factorial(¬
            item 1 of argumentsList)

    else if handlerName is "square" then
        return mathLibrary's square(¬
            item 1 of argumentsList)

    else if handlerName is "cube" then
        return mathLibrary's cube(¬
            item 1 of argumentsList)
    end if

    error "Unknown math handler: " & handlerName
end invokeMathHandler
