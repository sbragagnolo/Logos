"
I am the persistence layer of a Logos book: I read and write a folder tree below the book root folder, with one STON file per entity, one markdown file per chapter text and a resources folder per entity (figures and any other material). Folder names carry the collection index and the sanitized slug, so the on-disk order matches the model order and titles rename folders on save. The model itself knows nothing about STON or folders.
"
Class {
	#name : 'LogosStore',
	#superclass : 'Object',
	#instVars : [
		'book'
	],
	#category : 'Logos-Persistence',
	#package : 'Logos',
	#tag : 'Persistence'
}

{ #category : 'helpers' }
LogosStore class >> dataFileFor: aFolder prefix: aPrefix [
	"Answer the aPrefix.<slug>.ston file inside aFolder; every entity folder holds exactly one."

	^ aFolder children
		  detect: [ :eachFile | (eachFile basename beginsWith: aPrefix , '.') and: [ eachFile extension = 'ston' ] ]
		  ifNone: [ self error: 'Missing data file for ' , aPrefix , ' inside folder ' , aFolder basename ]
]

{ #category : 'instance creation' }
LogosStore class >> on: aLogosBook [

	^ self new
		  book: aLogosBook;
		  yourself
]

{ #category : 'instance creation' }
LogosStore class >> readBookFrom: aRootFolder [
	"Answer a new LogosBook rebuilt from the folder tree below aRootFolder, in the layout produced by saveBook."

	| book bookData characterTable |
	bookData := self readStonFrom: aRootFolder / 'book.ston'.
	book := LogosBook titled: (bookData at: #title).
	characterTable := self readCharactersFrom: aRootFolder into: book.
	self readEpisodesFrom: aRootFolder into: book using: characterTable.
	self readPartsFrom: aRootFolder bookData: bookData into: book.
	self readSourcesFrom: aRootFolder into: book.
	book rootFolder: aRootFolder.
	^ book
]

{ #category : 'reading' }
LogosStore class >> readCharactersFrom: aRootFolder into: aLogosBook [
	"Load the character folders into aLogosBook and answer the slug -> character table so relations can be resolved."

	| charactersFolder characterFolderList characterTable |
	charactersFolder := aRootFolder / 'characters'.
	characterTable := Dictionary new.
	charactersFolder exists ifTrue: [
			characterFolderList := charactersFolder children sorted: [ :first :second | first basename < second basename ].
			characterFolderList do: [ :eachFolder |
					| eachData eachCharacter |
					eachData := self readStonFrom: (self dataFileFor: eachFolder prefix: 'character').
					eachCharacter := LogosCharacter named: (eachData at: #name).
					eachCharacter
						birthDate: (eachData at: #birthDate ifAbsent: [ '' ]);
						birthPlace: (eachData at: #birthPlace ifAbsent: [ '' ]);
						deathDate: (eachData at: #deathDate ifAbsent: [ '' ]);
						deathPlace: (eachData at: #deathPlace ifAbsent: [ '' ]);
						portraitUrl: (eachData at: #portraitUrl ifAbsent: [ '' ]).
					(eachData at: #styles ifAbsent: [ #(  ) ]) do: [ :eachStyle | eachCharacter addStyle: eachStyle ].
					eachFolder children
						detect: [ :eachFile | eachFile extension = 'md' ]
						ifFound: [ :eachMarkdown | eachCharacter biography: (eachMarkdown readStreamDo: [ :eachStream | eachStream contents ]) ].
					characterTable at: (self slugFromFolderName: eachFolder basename) put: eachCharacter.
					aLogosBook addCharacter: eachCharacter ].
			characterFolderList do: [ :eachFolder |
					| eachData |
					eachData := self readStonFrom: (self dataFileFor: eachFolder prefix: 'character').
					(eachData at: #knownMasters ifAbsent: [ #(  ) ]) do: [ :eachMasterSlug |
							characterTable at: eachMasterSlug ifPresent: [ :eachMaster |
									characterTable
										at: (self slugFromFolderName: eachFolder basename)
										ifPresent: [ :eachCharacter | eachCharacter knowsMaster: eachMaster ] ] ] ] ].
	^ characterTable
]

{ #category : 'reading' }
LogosStore class >> readEpisodesFrom: aRootFolder into: aLogosBook using: aCharacterTable [

	| episodesFolder episodeFolderList |
	episodesFolder := aRootFolder / 'episodes'.
	episodesFolder exists ifTrue: [
			episodeFolderList := episodesFolder children sorted: [ :first :second | first basename < second basename ].
			episodeFolderList do: [ :eachFolder |
					| eachData eachEpisode |
					eachData := self readStonFrom: (self dataFileFor: eachFolder prefix: 'episode').
					eachEpisode := LogosEpisode titled: (eachData at: #title).
					eachEpisode
						date: (eachData at: #date ifAbsent: [ '' ]);
						place: (eachData at: #place ifAbsent: [ '' ]);
						latitude: (eachData at: #latitude ifAbsent: [ '' ]);
						longitude: (eachData at: #longitude ifAbsent: [ '' ]);
						context: (eachData at: #context ifAbsent: [ '' ]);
						impact: (eachData at: #impact ifAbsent: [ '' ]).
					eachFolder children
						detect: [ :eachFile | eachFile extension = 'md' ]
						ifFound: [ :eachMarkdown | eachEpisode narration: (eachMarkdown readStreamDo: [ :eachStream | eachStream contents ]) ].
					(eachData at: #participants ifAbsent: [ #(  ) ]) do: [ :eachSlug |
						aCharacterTable at: eachSlug ifPresent: [ :eachCharacter | eachEpisode addParticipant: eachCharacter ] ].
					aLogosBook addEpisode: eachEpisode ] ]
]

{ #category : 'reading' }
LogosStore class >> readPartsFrom: aRootFolder bookData: aBookData into: aLogosBook [
	| partsFolder partFolderList |
	partsFolder := aRootFolder / 'parts'.
	partsFolder exists ifTrue: [
			partFolderList := aBookData at: #parts ifAbsent: [
			                  (partsFolder children sorted: [ :first :second | first basename < second basename ]) collect: [ :eachFolder |
				                  eachFolder basename ] ].
			partFolderList do: [ :eachPartFolderName |
					| eachPartFolder eachPartData eachChaptersFolder eachPart chapterFolderNames |
					eachPartFolder := partsFolder / eachPartFolderName.
					eachChaptersFolder := eachPartFolder / 'chapters'.
					eachPartData := self readStonFrom: (self dataFileFor: eachPartFolder prefix: 'part').
					eachPart := LogosPart new title: (eachPartData at: #title).
					eachPart includeForExport: (eachPartData at: #includeForExport ifAbsent: [ true ]).
					eachChaptersFolder exists ifTrue: [
							chapterFolderNames := eachPartData at: #chapters ifAbsent: [
							                      (eachChaptersFolder children sorted: [ :first :second | first basename < second basename ])
								                      collect: [ :eachFolder | eachFolder basename ] ].
							chapterFolderNames do: [ :eachChapterFolderName |
									| eachChapterFolder eachChapterData eachChapter |
									eachChapterFolder := eachChaptersFolder / eachChapterFolderName.
									eachChapterData := self readStonFrom: (self dataFileFor: eachChapterFolder prefix: 'chapter').
									eachChapter := LogosChapter new title: (eachChapterData at: #title).
									eachChapter includeForExport: (eachChapterData at: #includeForExport ifAbsent: [ true ]).
									eachChapterFolder children
										detect: [ :eachFile | eachFile extension = 'md' ]
										ifFound: [ :eachMarkdown | eachChapter text: (eachMarkdown readStreamDo: [ :eachStream | eachStream contents ]) ].
									eachPart addChapter: eachChapter ] ].
					aLogosBook addPart: eachPart ] ]

]

{ #category : 'reading' }
LogosStore class >> readSourcesFrom: aRootFolder into: aLogosBook [

	| sourcesFolder sourceFolderList |
	sourcesFolder := aRootFolder / 'sources'.
	sourcesFolder exists ifTrue: [
			sourceFolderList := sourcesFolder children sorted: [ :first :second | first basename < second basename ].
			sourceFolderList do: [ :eachFolder |
					| eachData eachSource eachReference |
					eachData := self readStonFrom: (self dataFileFor: eachFolder prefix: 'source').
					eachSource := LogosResource new
						              name: (eachData at: #name);
						              yourself.
					eachSource
						quote: (eachData at: #quote ifAbsent: [ '' ]);
						notes: (eachData at: #notes ifAbsent: [ '' ]).
					eachReference := eachData at: #sourceReference ifAbsent: [ '' ].
					eachReference notEmpty ifTrue: [ eachSource sourceReference: aRootFolder / eachReference ].
					aLogosBook addResource: eachSource ] ]
]

{ #category : 'helpers' }
LogosStore class >> readStonFrom: aFileReference [
	"Answer the STON-decoded object stored in aFileReference."

	^ aFileReference readStreamDo: [ :eachStream | STON fromStream: eachStream ]
]

{ #category : 'slug' }
LogosStore class >> slugFor: aString [
	"Answer a deterministic filesystem-safe slug: lowercase, Spanish accents transliterated, any other non alphanumeric character folded into a single hyphen, leading and trailing hyphens trimmed."

	| normalized |
	normalized := aString asLowercase.
	#( #( $á $a ) #( $à $a ) #( $â $a ) #( $ã $a ) #( $é $e ) #( $è $e ) #( $ê $e ) #( $ë $e ) #( $í $i ) #( $ì $i ) #( $î $i )
	   #( $ï $i ) #( $ó $o ) #( $ò $o ) #( $ô $o ) #( $õ $o ) #( $ú $u ) #( $ù $u ) #( $û $u ) #( $ü $u ) #( $ñ $n ) #( $ç $c ) )
		do: [ :eachPair | normalized := normalized copyReplaceAll: eachPair first asString with: eachPair second asString ].
	^ self trimHyphensFrom: (String streamContents: [ :eachStream |
				   | previousWasHyphen |
				   previousWasHyphen := true.
				   normalized do: [ :eachCharacter |
						   | isAlphanumeric |
						   isAlphanumeric := (eachCharacter between: $a and: $z) or: [ eachCharacter between: $0 and: $9 ].
						   isAlphanumeric
							   ifTrue: [
									   eachStream nextPut: eachCharacter.
									   previousWasHyphen := false ]
							   ifFalse: [
									   previousWasHyphen ifFalse: [ eachStream nextPut: $- ].
									   previousWasHyphen := true ] ] ])
]

{ #category : 'helpers' }
LogosStore class >> slugFromFolderName: aFolderName [
	"Answer the slug part of a '<index>-<slug>' folder name."

	| separatorIndex |
	separatorIndex := aFolderName indexOf: $-.
	separatorIndex isZero
		ifTrue: [ ^ aFolderName ].
	^ aFolderName copyFrom: separatorIndex + 1 to: aFolderName size

]

{ #category : 'slug' }
LogosStore class >> trimHyphensFrom: aString [

	| trimmed |
	trimmed := aString.
	[ trimmed notEmpty and: [ trimmed first == $- ] ] whileTrue: [ trimmed := trimmed allButFirst ].
	[ trimmed notEmpty and: [ trimmed last == $- ] ] whileTrue: [ trimmed := trimmed allButLast ].
	^ trimmed
]

{ #category : 'writing' }
LogosStore class >> writeCharacterSton: aLogosCharacter on: aCharacterFolder [

	^ self
		  writeSton: (Dictionary new
				   at: #name put: aLogosCharacter name;
				   at: #birthDate put: (aLogosCharacter birthDate ifNil: [ '' ]);
				   at: #birthPlace put: (aLogosCharacter birthPlace ifNil: [ '' ]);
				   at: #deathDate put: (aLogosCharacter deathDate ifNil: [ '' ]);
				   at: #deathPlace put: (aLogosCharacter deathPlace ifNil: [ '' ]);
				   at: #portraitUrl put: (aLogosCharacter portraitUrl ifNil: [ '' ]);
				   at: #styles put: aLogosCharacter styles asArray;
				   at: #knownMasters put: (aLogosCharacter knownMasters collect: [ :eachMaster | self slugFor: eachMaster name ]) asArray;
				   yourself)
		  on: aCharacterFolder / ('character.' , (self slugFor: aLogosCharacter name) , '.ston')
]

{ #category : 'writing' }
LogosStore class >> writeEpisodeSton: aLogosEpisode on: aEpisodeFolder [

	^ self
		  writeSton: (Dictionary new
				   at: #title put: aLogosEpisode title;
				   at: #date put: (aLogosEpisode date ifNil: [ '' ]);
				   at: #place put: (aLogosEpisode place ifNil: [ '' ]);
				   at: #latitude put: (aLogosEpisode latitude ifNil: [ '' ]);
				   at: #longitude put: (aLogosEpisode longitude ifNil: [ '' ]);
				   at: #context put: (aLogosEpisode context ifNil: [ '' ]);
				   at: #impact put: (aLogosEpisode impact ifNil: [ '' ]);
				   at: #participants
				   put: (aLogosEpisode participants collect: [ :eachParticipant | self slugFor: eachParticipant name ]) asArray;
				   yourself)
		  on: aEpisodeFolder / ('episode.' , (self slugFor: aLogosEpisode title) , '.ston')
]

{ #category : 'accessing' }
LogosStore >> book [

	^ book
]

{ #category : 'accessing' }
LogosStore >> book: aLogosBook [

	              book := aLogosBook
]

{ #category : 'helpers' }
LogosStore >> displayNameFor: anEntity [
	^ (anEntity respondsTo: #title)
		ifTrue: [ anEntity title ]
		ifFalse: [ anEntity name ]

]

{ #category : 'helpers' }
LogosStore >> folderNameFor: anEntity index: anIndex [
	^ (self paddedIndexFor: anIndex) , '-' , (self slugFor: (self displayNameFor: anEntity))

]

{ #category : 'initialization' }
LogosStore >> initialize [

	super initialize.
	book := nil
]

{ #category : 'helpers' }
LogosStore >> paddedIndexFor: anIndex [
	^ (anIndex printString size < 2
		ifTrue: [ '0' , anIndex printString ]
		ifFalse: [ anIndex printString ])

]

{ #category : 'helpers' }
LogosStore >> relativePathFor: aPathOrNil [
	"Answer the path of aPathOrNil relative to the book root folder when it lives inside it; the full path otherwise; empty when there is none; plain strings such as source URLs pass through."

	| eachName rootPrefix |
	aPathOrNil ifNil: [ ^ '' ].
	aPathOrNil isString ifTrue: [ ^ aPathOrNil ].
	eachName := aPathOrNil fullName.
	rootPrefix := self root fullName , '/'.
	(eachName beginsWith: rootPrefix) ifTrue: [ ^ eachName copyFrom: rootPrefix size + 1 to: eachName size ].
	^ eachName
]

{ #category : 'accessing' }
LogosStore >> root [
	"Answer the file reference of the book root folder."

	^ book rootFolder
]

{ #category : 'saving' }
LogosStore >> saveBook [
	              "Write the complete book tree below the book root folder: book.ston, parts with chapter folders, characters, episodes and sources."

	              book rootFolder isNil ifTrue: [ self error: 'The book has no root folder yet' ].
	               book rootFolder ensureCreateDirectory.
	               self writeBookStonOn: book rootFolder.
	                self saveParts.
	                self saveCharacters.
	                self saveEpisodes.
	                self saveSources
]

{ #category : 'saving' }
LogosStore >> saveChapter: aLogosChapter [
	"Write the chapter tree of the owning part: the given chapter (and its siblings) plus the part index file."

	| owningPart partFolder |
	book rootFolder isNil ifTrue: [ self error: 'The book has no root folder yet' ].
	owningPart := book parts
		              detect: [ :eachPart | eachPart chapters includes: aLogosChapter ]
		              ifNone: [ self error: 'The chapter is not part of the book' ].
	partFolder := book rootFolder / 'parts' / (self folderNameFor: owningPart index: (book parts indexOf: owningPart)).
	partFolder ensureCreateDirectory.
	(partFolder / 'resources') ensureCreateDirectory.
	(partFolder / 'chapters') ensureCreateDirectory.
	owningPart chapters withIndexDo: [ :eachChapter :eachIndex |
		                                                          self
			                                       writeChapterFiles: eachChapter
			                                       in: partFolder / 'chapters'
			                                      index: eachIndex ].
	                                                          self writePartSton: owningPart on: partFolder
]

{ #category : 'saving' }
LogosStore >> saveCharacter: aLogosCharacter [
	"Write the folder of one character: data file, biography markdown and resources folder."

	| characterIndex characterFolder |
	book rootFolder isNil
		ifTrue: [ self error: 'The book has no root folder yet' ].
	characterIndex := book characters indexOf: aLogosCharacter.
	characterIndex = 0
		ifTrue: [ self error: 'The character is not part of the book' ].
	characterFolder := book rootFolder / 'characters' / (self folderNameFor: aLogosCharacter index: characterIndex).
	characterFolder ensureCreateDirectory.
	(characterFolder / 'resources') ensureCreateDirectory.
	self writeCharacterFiles: aLogosCharacter on: characterFolder

]

{ #category : 'saving' }
LogosStore >> saveCharacters [

	| charactersFolder |
	charactersFolder := book rootFolder / 'characters'.
	charactersFolder ensureCreateDirectory.
	book characters withIndexDo: [ :eachCharacter :eachIndex |
		| eachCharacterFolder |
		eachCharacterFolder := charactersFolder / (self folderNameFor: eachCharacter index: eachIndex).
		eachCharacterFolder ensureCreateDirectory.
		(eachCharacterFolder / 'resources') ensureCreateDirectory.
		self writeCharacterFiles: eachCharacter on: eachCharacterFolder ]

]

{ #category : 'saving' }
LogosStore >> saveEpisode: aLogosEpisode [
	"Write the folder of one episode: data file, narration markdown and resources folder."

	| episodeIndex episodeFolder |
	book rootFolder isNil
		ifTrue: [ self error: 'The book has no root folder yet' ].
	episodeIndex := book episodes indexOf: aLogosEpisode.
	episodeIndex = 0
		ifTrue: [ self error: 'The episode is not part of the book' ].
	episodeFolder := book rootFolder / 'episodes' / (self folderNameFor: aLogosEpisode index: episodeIndex).
	episodeFolder ensureCreateDirectory.
	(episodeFolder / 'resources') ensureCreateDirectory.
	self writeEpisodeFiles: aLogosEpisode on: episodeFolder

]

{ #category : 'saving' }
LogosStore >> saveEpisodes [

	| episodesFolder |
	episodesFolder := book rootFolder / 'episodes'.
	episodesFolder ensureCreateDirectory.
	book episodes withIndexDo: [ :eachEpisode :eachIndex |
		| eachEpisodeFolder |
		eachEpisodeFolder := episodesFolder / (self folderNameFor: eachEpisode index: eachIndex).
		eachEpisodeFolder ensureCreateDirectory.
		(eachEpisodeFolder / 'resources') ensureCreateDirectory.
		self writeEpisodeFiles: eachEpisode on: eachEpisodeFolder ]

]

{ #category : 'saving' }
LogosStore >> saveParts [

	| partsFolder |
	partsFolder := book rootFolder / 'parts'.
	partsFolder ensureCreateDirectory.
	book parts withIndexDo: [ :eachPart :eachIndex |
		| eachPartFolder |
		eachPartFolder := partsFolder / (self folderNameFor: eachPart index: eachIndex).
		eachPartFolder ensureCreateDirectory.
		(eachPartFolder / 'resources') ensureCreateDirectory.
		(eachPartFolder / 'chapters') ensureCreateDirectory.
		eachPart chapters withIndexDo: [ :eachChapter :eachChapterIndex |
			self writeChapterFiles: eachChapter in: (eachPartFolder / 'chapters') index: eachChapterIndex ].
		self writePartSton: eachPart on: eachPartFolder ]

]

{ #category : 'saving' }
LogosStore >> saveSources [

	                | sourcesFolder |
	                sourcesFolder := book rootFolder / 'sources'.
	                sourcesFolder ensureCreateDirectory.
	                book resources withIndexDo: [ :eachSource :eachIndex |
			                                      | eachSourceFolder |
			                                      eachSourceFolder := sourcesFolder / (self folderNameFor: eachSource index: eachIndex).
			                                      eachSourceFolder ensureCreateDirectory.
			                                      (eachSourceFolder / 'resources') ensureCreateDirectory.
			                                      self writeSourceSton: eachSource on: eachSourceFolder ]
]

{ #category : 'helpers' }
LogosStore >> slugFor: aString [
	^ self class slugFor: aString

]

{ #category : 'writing' }
LogosStore >> writeBookStonOn: aRootFolder [
	"Write the book index file: its title and the ordered list of part folder names."

	| partFolderNames |
	partFolderNames := book parts withIndexCollect: [ :eachPart :eachIndex | self folderNameFor: eachPart index: eachIndex ].
	self writeSton: (Dictionary new
		at: #title put: book title;
		at: #parts put: partFolderNames asArray;
		yourself) on: (aRootFolder / 'book.ston')

]

{ #category : 'writing' }
LogosStore >> writeChapterFiles: aLogosChapter in: aChaptersFolder index: anIndex [
	"Write the chapter folder: the STON index with title/export flag and the markdown file with the text."
	| chapterFolder chapterSlug |
	chapterSlug := self slugFor: aLogosChapter title.
	chapterFolder := aChaptersFolder / ((self paddedIndexFor: anIndex) , '-' , chapterSlug).
	chapterFolder ensureCreateDirectory.
	self writeSton: (Dictionary new
		at: #title put: aLogosChapter title;
		at: #includeForExport put: aLogosChapter includeForExport;
		yourself) on: (chapterFolder / ('chapter.' , chapterSlug , '.ston')).
	self writeText: aLogosChapter text on: (chapterFolder / ('chapter.' , chapterSlug , '.md'))

]

{ #category : 'writing' }
LogosStore >> writeCharacterFiles: aLogosCharacter on: aCharacterFolder [
	"Write the character data file, the biography markdown file and, when the character has a portrait, the portrait image file of the save format."

	self writeCharacterSton: aLogosCharacter on: aCharacterFolder.
	self writeText: (aLogosCharacter biography ifNil: [ '' ]) on: (aCharacterFolder / ('character.' , (self slugFor: aLogosCharacter name) , '.md')).
	LogosPortraitLibrary writePortraitFileForUrl: aLogosCharacter portraitUrl intoFolder: aCharacterFolder
]

{ #category : 'writing' }
LogosStore >> writeCharacterSton: aLogosCharacter on: aCharacterFolder [

	^ self
		  writeSton: (Dictionary new
				   at: #name put: aLogosCharacter name;
				   at: #birthDate put: (aLogosCharacter birthDate ifNil: [ '' ]);
				   at: #birthPlace put: (aLogosCharacter birthPlace ifNil: [ '' ]);
				   at: #deathDate put: (aLogosCharacter deathDate ifNil: [ '' ]);
				   at: #deathPlace put: (aLogosCharacter deathPlace ifNil: [ '' ]);
				   at: #portraitUrl put: (aLogosCharacter portraitUrl ifNil: [ '' ]);
				   at: #styles put: aLogosCharacter styles asArray;
				   at: #knownMasters put: (aLogosCharacter knownMasters collect: [ :eachMaster | self slugFor: eachMaster name ]) asArray;
				   yourself)
		  on: aCharacterFolder / ('character.' , (self slugFor: aLogosCharacter name) , '.ston')
]

{ #category : 'writing' }
LogosStore >> writeEpisodeFiles: aLogosEpisode on: aEpisodeFolder [
	"Write the episode data file and the narration markdown file."

	self writeEpisodeSton: aLogosEpisode on: aEpisodeFolder.
	self writeText: (aLogosEpisode narration ifNil: [ '' ]) on: (aEpisodeFolder / ('episode.' , (self slugFor: aLogosEpisode title) , '.md'))

]

{ #category : 'writing' }
LogosStore >> writeEpisodeSton: aLogosEpisode on: aEpisodeFolder [

	^ self
		  writeSton: (Dictionary new
				   at: #title put: aLogosEpisode title;
				   at: #date put: (aLogosEpisode date ifNil: [ '' ]);
				   at: #place put: (aLogosEpisode place ifNil: [ '' ]);
				   at: #latitude put: (aLogosEpisode latitude ifNil: [ '' ]);
				   at: #longitude put: (aLogosEpisode longitude ifNil: [ '' ]);
				   at: #context put: (aLogosEpisode context ifNil: [ '' ]);
				   at: #impact put: (aLogosEpisode impact ifNil: [ '' ]);
				   at: #participants
				   put: (aLogosEpisode participants collect: [ :eachParticipant | self slugFor: eachParticipant name ]) asArray;
				   yourself)
		  on: aEpisodeFolder / ('episode.' , (self slugFor: aLogosEpisode title) , '.ston')
]

{ #category : 'writing' }
LogosStore >> writePartSton: aLogosPart on: aPartFolder [
	"Write the part index file: its title, the ordered list of chapter folder names and the export flag."
	| chapterFolderNames |
	chapterFolderNames := aLogosPart chapters withIndexCollect: [ :eachChapter :eachIndex | (self paddedIndexFor: eachIndex) , '-' , (self slugFor: eachChapter title) ].
	self writeSton: (Dictionary new
		at: #title put: aLogosPart title;
		at: #chapters put: chapterFolderNames asArray;
		at: #includeForExport put: aLogosPart includeForExport;
		yourself) on: (aPartFolder / ('part.' , (self slugFor: aLogosPart title) , '.ston'))
]

{ #category : 'writing' }
LogosStore >> writeSourceSton: aLogosResource on: aSourceFolder [

	^ self writeSton: (Dictionary new
		at: #name put: aLogosResource name;
		at: #quote put: (aLogosResource quote ifNil: [ '' ]);
		at: #notes put: (aLogosResource notes ifNil: [ '' ]);
		at: #sourceReference put: (self relativePathFor: aLogosResource sourceReference);
		yourself) on: (aSourceFolder / ('source.' , (self slugFor: aLogosResource name) , '.ston'))

]

{ #category : 'writing' }
LogosStore >> writeSton: aDictionary on: aFileReference [

	                                                                                     aFileReference deleteIfAbsent: [ 0 ].
	                                                                                     aFileReference writeStreamDo: [ :eachStream |
		                                                                                     eachStream nextPutAll:
			                                                                                     (STON toString: aDictionary) ]
]

{ #category : 'writing' }
LogosStore >> writeText: aString on: aFileReference [

	                                                                                     aFileReference deleteIfAbsent: [ 0 ].
	                                                                                     aFileReference writeStreamDo: [ :eachStream |
		                                                                                     eachStream nextPutAll: aString ]
]
