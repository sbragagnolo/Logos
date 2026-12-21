"
Exports the Wutan book to Markdown and PDF.

The export writes up to three documents into the chosen directory: the book (all parts and chapters), the characters (alphabetically ordered, complete sheets with sources included) and the episodes (ordered by date, from the newest to the oldest). Markdown files carry the 01-, 02-, 03- prefixes; the same texts are rendered to PDF with LogosPdfWriter.
"
Class {
	#name : 'LogosExporter',
	#superclass : 'Object',
	#instVars : [
		'folderRef'
	],
	#category : 'Logos-Exporting',
	#package : 'Logos',
	#tag : 'Exporting'
}

{ #category : 'exporting' }
LogosExporter class >> export: aLogosBook format: aSymbol directory: aDirectory book: includeBook characters: includeCharacters episodes: includeEpisodes [
	"Answer the list of exported files for the chosen options." 
	^ (self new)
		export: aLogosBook
		format: aSymbol
		directory: aDirectory
		book: includeBook
		characters: includeCharacters
		episodes: includeEpisodes
]

{ #category : 'markdown' }
LogosExporter >> bookMarkdown: aLogosBook [
	"Answer the Markdown text of the book: title and every part marked for export with its marked chapters, in order."
	| out |
	out := String new writeStream.
	out nextPutAll: '# ' , aLogosBook title; nextPutAll: String cr.
	aLogosBook includedParts do: [ :eachPart |
		out nextPutAll: String cr; nextPutAll: '# ' , eachPart title; nextPutAll: String cr.
		(aLogosBook includedChaptersOf: eachPart) do: [ :eachChapter |
			out nextPutAll: String cr; nextPutAll: '## ' , eachChapter title; nextPutAll: String cr; nextPutAll: String cr.
			eachChapter text ifNotNil: [ out nextPutAll: eachChapter text ] ] ].
	^ out contents
]

{ #category : 'markdown' }
LogosExporter >> characterSheetMarkdown: aLogosCharacter [
	"Answer the complete Markdown sheet of one character."
	| out |
	out := String new writeStream.
	out nextPutAll: '## ' , aLogosCharacter displayName; nextPutAll: String cr; nextPutAll: String cr.
	out nextPutAll: '- Birth: ' , (aLogosCharacter birthDate ifEmpty: [ 'unknown' ]); nextPutAll: String cr.
	out nextPutAll: '- Birth place: ' , (aLogosCharacter birthPlace ifEmpty: [ 'unknown' ]); nextPutAll: String cr.
	out nextPutAll: '- Death: ' , (aLogosCharacter deathDate ifEmpty: [ 'none recorded' ]); nextPutAll: String cr.
	out nextPutAll: '- Death place: ' , (aLogosCharacter deathPlace ifEmpty: [ 'none recorded' ]); nextPutAll: String cr.
	aLogosCharacter portraitUrl ifNotEmpty: [ out nextPutAll: '- Portrait: ' , aLogosCharacter portraitUrl; nextPutAll: String cr ].
	aLogosCharacter styles ifNotEmpty: [ out nextPutAll: '- Styles: ' , ((aLogosCharacter styles joinUsing: ', ')); nextPutAll: String cr ].
	aLogosCharacter knownMasters ifNotEmpty: [ out nextPutAll: '- Masters: ' , ((aLogosCharacter knownMasters collect: [ :each | each name ]) joinUsing: ', '); nextPutAll: String cr ].
	out nextPutAll: String cr.
	aLogosCharacter biography ifNotEmpty: [ out nextPutAll: aLogosCharacter biography; nextPutAll: String cr ].
	^ out contents
]

{ #category : 'markdown' }
LogosExporter >> charactersMarkdown: aLogosBook [
	"Answer the Markdown of every character of the book in alphabetical order."
	| sorted out |
	sorted := aLogosBook characters sorted: [ :first :second | first name asLowercase < second name asLowercase ].
	out := String new writeStream.
	out nextPutAll: '# Characters (' , sorted size asString , ')'; nextPutAll: String cr.
	sorted do: [ :eachCharacter |
		out nextPutAll: String cr; nextPutAll: (self characterSheetMarkdown: eachCharacter); nextPutAll: String cr ].
	^ out contents
]

{ #category : 'markdown' }
LogosExporter >> episodeSheetMarkdown: aLogosEpisode [
	"Answer the complete Markdown sheet of one episode."
	| out |
	out := String new writeStream.
	out nextPutAll: '## ' , aLogosEpisode displayName; nextPutAll: String cr; nextPutAll: String cr.
	out nextPutAll: '- Date: ' , (aLogosEpisode date ifEmpty: [ 'unknown' ]); nextPutAll: String cr.
	out nextPutAll: '- Place: ' , (aLogosEpisode place ifEmpty: [ 'unknown' ]); nextPutAll: String cr.
	aLogosEpisode mapUrl ifNotNil: [ out nextPutAll: '- Map: ' , aLogosEpisode mapUrl; nextPutAll: String cr ].
	aLogosEpisode context ifNotEmpty: [ out nextPutAll: '- Context: ' , aLogosEpisode context; nextPutAll: String cr ].
	aLogosEpisode impact ifNotEmpty: [ out nextPutAll: '- Impact: ' , aLogosEpisode impact; nextPutAll: String cr ].
	aLogosEpisode participants ifNotEmpty: [ out nextPutAll: '- Participants: ' , ((aLogosEpisode participants collect: [ :each | each displayName ]) joinUsing: ', '); nextPutAll: String cr ].
	out nextPutAll: String cr.
	aLogosEpisode narration ifNotEmpty: [ out nextPutAll: aLogosEpisode narration; nextPutAll: String cr ].
	^ out contents
]

{ #category : 'markdown' }
LogosExporter >> episodesMarkdown: aLogosBook [
	"Answer the Markdown of every episode of the book ordered by date, from the newest to the oldest."
	| sorted out |
	sorted := aLogosBook episodes sorted: [ :first :second | first dateYear > second dateYear ].
	out := String new writeStream.
	out nextPutAll: '# Episodes (' , sorted size asString , ', newest first)'; nextPutAll: String cr.
	sorted do: [ :eachEpisode |
		out nextPutAll: String cr; nextPutAll: (self episodeSheetMarkdown: eachEpisode); nextPutAll: String cr ].
	^ out contents
]

{ #category : 'exporting' }
LogosExporter >> export: aLogosBook format: aSymbol directory: aDirectory book: includeBook characters: includeCharacters episodes: includeEpisodes [
	"Write the requested documents of aLogosBook below aDirectory and answer the list of exported files."
	| exported out |
	folderRef := aDirectory / (self exportFolderNameFor: aLogosBook).
	folderRef ensureCreateDirectory.
	exported := OrderedCollection new.
	includeBook
		ifTrue: [ (aSymbol = #pdf)
				ifTrue: [ out := folderRef / '01-book.pdf'. LogosPdfWriter writePDFDocument: (self bookMarkdown: aLogosBook) onFile: out. exported add: out ]
				ifFalse: [ out := folderRef / '01-book.md'. out writeStreamDo: [ :each | each nextPutAll: (self bookMarkdown: aLogosBook) ]. exported add: out ] ].
	includeCharacters
		ifTrue: [ (aSymbol = #pdf)
				ifTrue: [ out := folderRef / '02-characters.pdf'. LogosPdfWriter writePDFDocument: (self charactersMarkdown: aLogosBook) onFile: out. exported add: out ]
				ifFalse: [ out := folderRef / '02-characters.md'. out writeStreamDo: [ :each | each nextPutAll: (self charactersMarkdown: aLogosBook) ]. exported add: out ] ].
	includeEpisodes
		ifTrue: [ (aSymbol = #pdf)
				ifTrue: [ out := folderRef / '03-episodes.pdf'. LogosPdfWriter writePDFDocument: (self episodesMarkdown: aLogosBook) onFile: out. exported add: out ]
				ifFalse: [ out := folderRef / '03-episodes.md'. out writeStreamDo: [ :each | each nextPutAll: (self episodesMarkdown: aLogosBook) ]. exported add: out ] ].
	^ exported
]

{ #category : 'private' }
LogosExporter >> exportFolderNameFor: aLogosBook [
	"Answer the subfolder name of the export: book slug plus export suffix."
	^ (LogosStore slugFor: aLogosBook title) , '-export'
]
