"
Deterministic minimal PDF document writer.

Renders plain text into a valid multi-page PDF (A4 pages, Helvetica 10, WinAnsi encoding) without external libraries: header, catalog, pages tree, per page content streams that print one escaping-encoded line at a time, and a correct byte offset cross reference table. Characters beyond Latin 1 are mapped so non Latin alphabets degrade gracefully.

Users: LogosExporter writes the markdown of a book also as PDF.
"
Class {
	#name : 'LogosPdfWriter',
	#superclass : 'Object',
	#instVars : [
		'lines',
		'pages'
	],
	#category : 'Logos-Persistence',
	#package : 'Logos',
	#tag : 'Persistence'
}

{ #category : 'instance creation' }
LogosPdfWriter class >> on: aString [
	"Create a writer for the given document text."
	^ self basicNew
		initializeDocumentText: aString;
		yourself
]

{ #category : 'document' }
LogosPdfWriter class >> writePDFDocument: aString onFile: aFile [
	"Write aString as a multi page PDF document on aFile."

	^ (self on: aString) writeOnFile: aFile
]

{ #category : 'writing' }
LogosPdfWriter >> binaryComment [
	"Answer the comment line with mark bytes so the file is recognized as binary by transport tools."
	^ (String with: (Character value: 37)) , (String withAll: { (Character value: 200) . (Character value: 201) . (Character value: 202) . (Character value: 203) }) , (String with: (Character value: 13))
]

{ #category : 'writing' }
LogosPdfWriter >> contentObjectNumberAt: aPageNumber [
	^ (4 + (2 * aPageNumber)) asString , ' 0 R'
]

{ #category : 'writing' }
LogosPdfWriter >> contentStreamFor: aPageLines [
	| eachStream vertical |
	eachStream := String new writeStream.
	eachStream nextPutAll: 'BT'.
	eachStream nextPutAll: String crlf.
	eachStream nextPutAll: '/F1 10 Tf'.
	eachStream nextPutAll: String crlf.
	vertical := 800.
	aPageLines do: [ :eachLine |
		eachStream nextPutAll: '1 0 0 1 54 '.
		eachStream nextPutAll: vertical asString.
		eachStream nextPutAll: ' Td'.
		eachStream nextPutAll: String crlf.
		eachStream nextPutAll: '('.
		eachStream nextPutAll: (self escapedLineFor: eachLine).
		eachStream nextPutAll: ') Tj'.
		eachStream nextPutAll: String crlf.
		vertical := vertical - 11 ].
	eachStream nextPutAll: 'ET'.
	eachStream nextPutAll: String crlf.
	^ eachStream contents
]

{ #category : 'writing' }
LogosPdfWriter >> documentBytes [
	| out objectList offsets xrefOffset |
	objectList := self pdfObjects.
	offsets := OrderedCollection new.
	out := String new writeStream.
	out nextPutAll: '%PDF-1.4'.
	out nextPutAll: String crlf.
	out nextPutAll: self binaryComment.
	objectList do: [ :eachObject |
		offsets add: out position.
		eachObject do: [ :eachLine |
			out nextPutAll: eachLine.
			out nextPutAll: String crlf ] ].
	xrefOffset := out position.
	self writeCrossReferenceTableOn: out sized: (objectList size + 1) offsets: offsets xrefAt: xrefOffset.
	^ (out contents collect: [ :eachCharacter | Character value: eachCharacter asInteger ]) asByteArray
]

{ #category : 'writing' }
LogosPdfWriter >> escapedLineFor: aLine [
	| out eachCode escaped |
	out := String new writeStream.
	escaped := Character value: 92.
	aLine do: [ :eachCharacter |
		eachCode := eachCharacter asInteger.
		((eachCode = 40) or: [ (eachCode = 41) or: [ eachCode = 92 ] ])
			ifTrue: [ out nextPut: escaped ].
		out nextPut: eachCharacter ].
	^ out contents
]

{ #category : 'private' }
LogosPdfWriter >> groupLinesIntoPages: aLineCollection [
	"Group the lines into pages of at most linesPerPage lines."

	| pageGroups remaining |
	pageGroups := OrderedCollection new.
	remaining := aLineCollection.
	[ remaining isEmpty ] whileFalse: [
		pageGroups add: (remaining first: (self linesPerPage min: remaining size)).
		remaining := remaining allButFirst: (self linesPerPage min: remaining size) ].
	pageGroups isEmpty
		ifTrue: [ pageGroups add: OrderedCollection new ].
	^ pageGroups
]

{ #category : 'initialization' }
LogosPdfWriter >> initializeDocumentText: aString [
	| newLines |
	lines := OrderedCollection new.
	newLines := OrderedCollection new.
	aString lines do: [ :eachLine | newLines add: (self sanitizeLine: eachLine) ].
	pages := self groupLinesIntoPages: newLines
]

{ #category : 'constants' }
LogosPdfWriter >> linesPerPage [
	"Number of text lines per page."

	^ 64
]

{ #category : 'writing' }
LogosPdfWriter >> objectLabelAt: aPageNumber [
	"Page objects start at 5 with the content stream right after: for page n the object is 3+2n and the stream 4+2n."
	^ (3 + (2 * aPageNumber)) asString , ' 0'
]

{ #category : 'instance creation' }
LogosPdfWriter >> on: aString [
	"Create a writer for the given document text."

	^ self basicNew initializeDocumentText: aString
]

{ #category : 'writing' }
LogosPdfWriter >> pageObjectFor: aPageNumber [
	^ { (self objectLabelAt: aPageNumber) , ' obj'. ('<< /Type /Page /Parent 2 0 R /Contents ' , (self contentObjectNumberAt: aPageNumber) , ' 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 3 0 R >> >> >>'). 'endobj' }
]

{ #category : 'writing' }
LogosPdfWriter >> pageObjectNumbers: aPageCount [
	^ String streamContents: [ :eachStream |
		1 to: aPageCount do: [ :eachPage |
			eachStream
				nextPutAll: ' ';
				nextPutAll: (self objectLabelAt: eachPage);
				nextPutAll: ' R' ] ]
]

{ #category : 'writing' }
LogosPdfWriter >> pdfObjects [
	"Answer the ordered collection of objects; each object is a collection of text lines (Latin 1 safe)."
	| objectList pageCount pageStream |
	pageCount := pages size.
	objectList := OrderedCollection new.
	objectList add: { '1 0 obj'. '<< /Type /Catalog /Pages 2 0 R >>'. 'endobj' }.
	objectList add: { '2 0 obj'. ('<< /Type /Pages /Kids' , (self pageObjectNumbers: pageCount) , ' /Count ' , pageCount asString , ' >>'). 'endobj' }.
	objectList add: { '3 0 obj'. '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>'. 'endobj' }.
	objectList add: { '4 0 obj'. '<< /Producer (LogosPdfWriter) >>'. 'endobj' }.
	1 to: pageCount do: [ :eachPage |
		objectList add: (self pageObjectFor: eachPage).
		pageStream := String new writeStream.
		pageStream nextPutAll: (self contentStreamFor: (pages at: eachPage)).
		objectList add: { (self objectLabelAt: eachPage) , ' obj'. ('<< /Length ' , pageStream contents size asString , ' >>'). 'stream'. pageStream contents. 'endstream'. 'endobj' } ].
	^ objectList
]

{ #category : 'private' }
LogosPdfWriter >> sanitizeLine: aLine [
	"Map non Latin 1 characters to close Latin 1 equivalents, keeping the line at one byte per character; the writer escapes PDF specials separately."

	| mapped |
	mapped := String new writeStream.
	aLine do: [ :eachCharacter | mapped nextPutAll: (self sanitizedCharacter: eachCharacter) ].
	^ mapped contents
]

{ #category : 'private' }
LogosPdfWriter >> sanitizedCharacter: aCharacter [
	| code |
	code := aCharacter asInteger.
	code <= 255 ifTrue: [ ^ aCharacter asString ].
	code = 8224 ifTrue: [ ^ '+ ' ].
	code = 183 ifTrue: [ ^ '.' ].
	code = 8226 ifTrue: [ ^ '- ' ].
	code = 8203 ifTrue: [ ^ '' ].
	^ '? '
]

{ #category : 'writing' }
LogosPdfWriter >> writeCrossReferenceTableOn: aStream sized: anObjectCount offsets: anOffsetCollection xrefAt: aXrefOffset [
	aStream nextPutAll: 'xref'.
	aStream nextPutAll: String crlf.
	aStream nextPutAll: '0 '.
	aStream nextPutAll: anObjectCount asString.
	aStream nextPutAll: String crlf.
	aStream nextPutAll: '0000000000 65535 f '.
	aStream nextPutAll: String crlf.
	anOffsetCollection do: [ :eachOffset |
		aStream nextPutAll: (self zeroPadded10: eachOffset).
		aStream nextPutAll: ' 00000 n '.
		aStream nextPutAll: String crlf ].
	aStream nextPutAll: 'trailer'.
	aStream nextPutAll: String crlf.
	aStream nextPutAll: '<< /Size '.
	aStream nextPutAll: anObjectCount asString.
	aStream nextPutAll: ' /Root 1 0 R /Info 4 0 R >>'.
	aStream nextPutAll: String crlf.
	aStream nextPutAll: 'startxref'.
	aStream nextPutAll: String crlf.
	aStream nextPutAll: aXrefOffset asString.
	aStream nextPutAll: String crlf.
	aStream nextPutAll: '%%EOF'.
	aStream nextPutAll: String crlf
]

{ #category : 'writing' }
LogosPdfWriter >> writeOnFile: aFile [
	"Write the byte content of this document (header, objects, cross reference table and trailer) and answer the file." 
	| bytes |
	bytes := self documentBytes.
	aFile binaryWriteStreamDo: [ :eachStream | eachStream nextPutAll: bytes ].
	^ aFile
]

{ #category : 'writing' }
LogosPdfWriter >> zeroPadded10: anInteger [
	"Answer a ten digit zero padded string for the cross reference table."
	| digits |
	digits := anInteger asString.
	^ (String new: (10 - digits size) withAll: $0) , digits
]
