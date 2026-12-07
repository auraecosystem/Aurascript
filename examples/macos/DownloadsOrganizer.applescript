-- AuraScript repository example: safe macOS Downloads organizer
-- Requires macOS, Finder automation permission, /usr/bin/zip, and Poppler's pdfunite.
-- Install Poppler with: brew install poppler
--
-- Behavior:
--   * Scans only files directly inside the current user's Downloads folder.
--   * Asks for confirmation before moving any files.
--   * Moves PDFs to Downloads/PDFs and supported images to Downloads/Images.
--   * Merges all PDFs except the generated merged.pdf into merged.pdf.
--   * Creates Images/images.zip from supported image files only.
--   * Writes Downloads/Lmlm_Report.txt through a temporary file.
--
-- This script does not delete source documents. Existing generated outputs are
-- replaced only after their new temporary outputs have been created successfully.

use scripting additions

property imageExtensions : {"jpg", "jpeg", "png", "heic"}
property pdfExtension : "pdf"

on joinText(theItems, theDelimiter)
	set previousDelimiters to AppleScript's text item delimiters
	try
		set AppleScript's text item delimiters to theDelimiter
		set joinedText to theItems as text
		set AppleScript's text item delimiters to previousDelimiters
		return joinedText
	on error errMsg number errNum
		set AppleScript's text item delimiters to previousDelimiters
		error errMsg number errNum
	end try
end joinText

on quotedPathsFrom(itemsList)
	set quotedItems to {}
	repeat with anItem in itemsList
		set end of quotedItems to quoted form of (POSIX path of (contents of anItem as alias))
	end repeat
	return my joinText(quotedItems, " ")
end quotedPathsFrom

on ensureFolder(parentAlias, folderName)
	tell application "Finder"
		if exists folder folderName of parentAlias then
			return (folder folderName of parentAlias) as alias
		else
			set createdFolder to make new folder at parentAlias with properties {name:folderName}
			return createdFolder as alias
		end if
	end tell
end ensureFolder

on collectFiles(folderAlias, wantedExtensions, excludedName)
	set matchingFiles to {}
	tell application "Finder"
		set folderItems to every file of folderAlias
		repeat with anItem in folderItems
			try
				set itemAlias to anItem as alias
				set itemName to name of anItem
				set itemExtension to name extension of anItem
				if itemName is not excludedName then
					repeat with wantedExtension in wantedExtensions
						ignoring case
							if itemExtension is (contents of wantedExtension) then
								set end of matchingFiles to itemAlias
								exit repeat
							end if
						end ignoring
					end repeat
				end if
			end try
		end repeat
	end tell
	return matchingFiles
end collectFiles

on writeTextAtomically(targetPath, fileContents)
	set temporaryPath to targetPath & ".tmp-" & (do shell script "uuidgen")
	set temporaryFile to POSIX file temporaryPath
	set fileReference to missing value
	try
		set fileReference to open for access temporaryFile with write permission
		set eof of fileReference to 0
		write fileContents to fileReference
		close access fileReference
		set fileReference to missing value
		do shell script "/bin/mv -f " & quoted form of temporaryPath & " " & quoted form of targetPath
	on error errMsg number errNum
		if fileReference is not missing value then
			try
				close access fileReference
			end try
		end if
		try
			do shell script "/bin/rm -f " & quoted form of temporaryPath
		end try
		error errMsg number errNum
	end try
end writeTextAtomically

on run
	set logMessages to {}
	set pdfMoveCount to 0
	set imageMoveCount to 0
	set pdfMergeStatus to "Not attempted"
	set zipStatus to "Not attempted"
	
	try
		set downloadsAlias to path to downloads folder
		set downloadsPOSIX to POSIX path of downloadsAlias
		set pdfFolderAlias to my ensureFolder(downloadsAlias, "PDFs")
		set imageFolderAlias to my ensureFolder(downloadsAlias, "Images")
		set pdfFolderPOSIX to POSIX path of pdfFolderAlias
		set imageFolderPOSIX to POSIX path of imageFolderAlias
		
		-- Snapshot the top-level source files before moving anything.
		set sourceFiles to {}
		tell application "Finder"
			set finderFiles to every file of downloadsAlias
			repeat with sourceFile in finderFiles
				set end of sourceFiles to sourceFile as alias
			end repeat
		end tell
		
		set plannedPDFs to {}
		set plannedImages to {}
		repeat with sourceAlias in sourceFiles
			try
				tell application "Finder"
					set sourceExtension to name extension of (contents of sourceAlias as alias)
				end tell
				ignoring case
					if sourceExtension is pdfExtension then
						set end of plannedPDFs to contents of sourceAlias
					else
						repeat with imageExtension in imageExtensions
							if sourceExtension is (contents of imageExtension) then
								set end of plannedImages to contents of sourceAlias
								exit repeat
							end if
						end repeat
					end if
				end ignoring
			end try
		end repeat
		
		set confirmationText to "Downloads organizer is ready." & linefeed & linefeed & ¬
			"PDF files to move: " & (count of plannedPDFs) & linefeed & ¬
			"Image files to move: " & (count of plannedImages) & linefeed & linefeed & ¬
			"Files will be moved into Downloads/PDFs and Downloads/Images. Continue?"
		set confirmation to display dialog confirmationText buttons {"Cancel", "Continue"} default button "Continue" cancel button "Cancel" with title "LMLM Downloads Organizer"
		
		-- Move from the captured snapshot, not a live Finder collection.
		tell application "Finder"
			repeat with sourceAlias in plannedPDFs
				try
					move (contents of sourceAlias as alias) to pdfFolderAlias
					set pdfMoveCount to pdfMoveCount + 1
				on error errMsg number errNum
					set end of logMessages to "PDF move failed: " & (POSIX path of (contents of sourceAlias as alias)) & " (" & errNum & "): " & errMsg
				end try
			end repeat
			
			repeat with sourceAlias in plannedImages
				try
					move (contents of sourceAlias as alias) to imageFolderAlias
					set imageMoveCount to imageMoveCount + 1
				on error errMsg number errNum
					set end of logMessages to "Image move failed: " & (POSIX path of (contents of sourceAlias as alias)) & " (" & errNum & "): " & errMsg
				end try
			end repeat
		end tell
		
		-- Re-scan destination folders after the moves. Never merge the prior output.
		set pdfFiles to my collectFiles(pdfFolderAlias, {pdfExtension}, "merged.pdf")
		if (count of pdfFiles) > 1 then
			try
				set pdfunitePath to do shell script "PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin; export PATH; command -v pdfunite"
				set temporaryPDF to pdfFolderPOSIX & ".merged-" & (do shell script "uuidgen") & ".pdf"
				set pdfArguments to my quotedPathsFrom(pdfFiles)
				do shell script quoted form of pdfunitePath & " " & pdfArguments & " " & quoted form of temporaryPDF
				do shell script "/bin/mv -f " & quoted form of temporaryPDF & " " & quoted form of (pdfFolderPOSIX & "merged.pdf")
				set pdfMergeStatus to "Merged " & (count of pdfFiles) & " source PDFs into merged.pdf"
			on error errMsg number errNum
				try
					do shell script "/bin/rm -f " & quoted form of temporaryPDF
				end try
				set pdfMergeStatus to "Failed (" & errNum & "): " & errMsg
			end try
		else
			set pdfMergeStatus to "Skipped: fewer than two source PDFs"
		end if
		
		set imageFiles to my collectFiles(imageFolderAlias, imageExtensions, "images.zip")
		if (count of imageFiles) > 0 then
			set temporaryDirectory to do shell script "/usr/bin/mktemp -d -t aura-images"
			set temporaryZIP to temporaryDirectory & "/images.zip"
			try
				do shell script "/usr/bin/zip -q -j " & quoted form of temporaryZIP & " " & my quotedPathsFrom(imageFiles)
				do shell script "/bin/mv -f " & quoted form of temporaryZIP & " " & quoted form of (imageFolderPOSIX & "images.zip")
				set zipStatus to "Archived " & (count of imageFiles) & " images into images.zip"
			on error errMsg number errNum
				set zipStatus to "Failed (" & errNum & "): " & errMsg
			end try
			try
				do shell script "/bin/rm -rf " & quoted form of temporaryDirectory
			end try
		else
			set zipStatus to "Skipped: no supported images found"
		end if
		
		set end of logMessages to "LMLM Downloads Organizer report"
		set end of logMessages to "Generated: " & ((current date) as text)
		set end of logMessages to "PDF files moved: " & pdfMoveCount
		set end of logMessages to "Image files moved: " & imageMoveCount
		set end of logMessages to "PDF merge: " & pdfMergeStatus
		set end of logMessages to "Image ZIP: " & zipStatus
		set end of logMessages to ""
		set end of logMessages to "PDF files currently in PDFs/:"
		set currentPDFs to my collectFiles(pdfFolderAlias, {pdfExtension}, "")
		repeat with pdfAlias in currentPDFs
			set end of logMessages to "  " & (name of (info for (contents of pdfAlias)))
		end repeat
		set end of logMessages to "Image files currently in Images/:"
		set currentImages to my collectFiles(imageFolderAlias, imageExtensions, "")
		repeat with imageAlias in currentImages
			set end of logMessages to "  " & (name of (info for (contents of imageAlias)))
		end repeat
		
		set reportText to my joinText(logMessages, linefeed) & linefeed
		my writeTextAtomically(downloadsPOSIX & "Lmlm_Report.txt", reportText)
		display dialog "Organizer finished." & linefeed & linefeed & ¬
			"PDFs moved: " & pdfMoveCount & linefeed & ¬
			"Images moved: " & imageMoveCount & linefeed & ¬
			"PDF merge: " & pdfMergeStatus & linefeed & ¬
			"Image ZIP: " & zipStatus & linefeed & linefeed & ¬
			"Report: Downloads/Lmlm_Report.txt" buttons {"OK"} default button "OK" with title "LMLM Downloads Organizer"
	on error errMsg number errNum
		if errNum is -128 then return
		display dialog "Organizer stopped (" & errNum & "):" & linefeed & errMsg buttons {"OK"} default button "OK" with title "LMLM Downloads Organizer"
	end try
end run
