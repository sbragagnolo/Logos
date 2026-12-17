"
I test the Logos folder persistence from the outside: the full save/load round trip with structure, relations and order, slug sanitization, the on-disk layout per entity (ston plus md plus resources), the single chapter save with title renames, and relative source references.
"
Class {
	#name : 'LogosStoreTest',
	#superclass : 'TestCase',
	#instVars : [
		'root',
		'book'
	],
	#category : 'Logos-Tests-Persistence',
	#package : 'Logos-Tests',
	#tag : 'Persistence'
}

{ #category : 'running' }
LogosStoreTest >> setUp [

	super setUp.
	book := LogosBook newWutan.
	root := (FileLocator temp / 'logos-store-tests' / (UUID new asString)) ensureCreateDirectory

]

{ #category : 'running' }
LogosStoreTest >> tearDown [

	root ifNotNil: [ root ensureDeleteAll ].
	root := nil.
	book := nil.
	super tearDown

]

{ #category : 'tests' }
LogosStoreTest >> testChapterTitleRenameWritesNewFolder [

	| chapter chaptersFolder newChapterFolder oldChapterFolder |
	book saveTo: root.
	chapter := book parts first chapters first.
	chapter title: 'The founding of the school'.
	chapter text: 'renamed text'.
	book saveChapter: chapter.
	chaptersFolder := root / 'parts' / '01-part-one-origins-and-the-lineage' / 'chapters'.
	newChapterFolder := chaptersFolder / '01-the-founding-of-the-school'.
	self assert: newChapterFolder exists.
	self
		assert: (newChapterFolder / 'chapter.the-founding-of-the-school.md' readStreamDo: [ :eachStream | eachStream contents ])
		equals: 'renamed text'.
	self
		assert: (newChapterFolder / 'chapter.the-founding-of-the-school.ston' readStreamDo: [ :eachStream |
				 (STON fromStream: eachStream) at: #title ])
		equals: 'The founding of the school'.
	oldChapterFolder := chaptersFolder / '01-the-founding-of-wutan'.
	self assert: oldChapterFolder exists.
	self assert: oldChapterFolder isDirectory
]

{ #category : 'tests' }
LogosStoreTest >> testLoadRestoresSourcesWithRelativeReference [

	| loaded |
	(root / 'material') ensureCreateDirectory.
	(root / 'material' / 'cronica.md') writeStreamDo: [ :eachStream | eachStream nextPutAll: 'fuente' ].
	book := LogosBook titled: 'Con fuentes'.
	book addResource: ((LogosResource new
		name: 'Crónica de Cangzhou';
		quote: 'q';
		notes: 'n') sourceReference: root / 'material' / 'cronica.md').
	book saveTo: root.
	loaded := LogosBook loadFrom: root.
	self assert: loaded resources size equals: 1.
	self assert: loaded resources first name equals: 'Crónica de Cangzhou'.
	self
		assert: (loaded resources first sourceReference fullName)
		equals: (root / 'material' / 'cronica.md') fullName

]

{ #category : 'tests' }
LogosStoreTest >> testRoundTripRestoresBiographyAndNarration [

	| loaded |
	book characters first biography: '# Li Shuwen

The divine spear.'.
	book episodes first narration: 'The school was founded on a rainy day.'.
	book saveTo: root.
	loaded := LogosBook loadFrom: root.
	self assert: loaded characters first biography equals: '# Li Shuwen

The divine spear.'.
	self assert: loaded episodes first narration equals: 'The school was founded on a rainy day.'.
	self assert: (root / 'characters' / '01-li-shuwen' / 'character.li-shuwen.md') exists.
	self assert: (root / 'episodes' / '01-founding-of-wutan' / 'episode.founding-of-wutan.md') exists
]

{ #category : 'tests' }
LogosStoreTest >> testRoundTripRestoresStructureRelationsAndOrder [

	| loaded loadedPart loadedEpisode |
	book saveTo: root.
	loaded := LogosBook loadFrom: root.
	self assert: loaded title equals: 'Wutan, a school of Taiwanese kung fu'.
	self assert: loaded rootFolder notNil.
	self assert: loaded parts size equals: 1.
	loadedPart := loaded parts first.
	self
		assert: (loadedPart chapters collect: [ :each | each title ]) asArray
		equals: #( 'The founding of Wutan' 'Li Shuwen, the divine spear' ).
	self assert: (loaded characters collect: [ :each | each name ]) asArray equals: #( 'Li Shuwen' 'Liu Yunqiao' ).
	self assert: loaded characters first styles asArray equals: #( 'Bajiquan' 'Piguazhang' ).
	self assert: loaded characters first portraitUrl notEmpty.
	self assert: loaded characters second knownMasters first == loaded characters first.
	loadedEpisode := loaded episodes first.
	self assert: loadedEpisode title equals: 'Founding of Wutan'.
	self assert: loadedEpisode place equals: 'Jilin Road, Taipei, Taiwan'.
	self assert: loadedEpisode latitude equals: '25.0628'.
	self assert: loadedEpisode longitude equals: '121.5490'.
	self assert: loadedEpisode participants first == loaded characters second
]

{ #category : 'tests' }
LogosStoreTest >> testSaveChapterWritesMarkdownFile [

	| chapter chapterFolder |
	book saveTo: root.
	chapter := book parts first chapters first.
	chapter text: '# The founding of Wutan.'.
	book saveChapter: chapter.
	chapterFolder := root / 'parts' / '01-part-one-origins-and-the-lineage' / 'chapters' / '01-the-founding-of-wutan'.
	self assert: chapterFolder exists.
	self
		assert: (chapterFolder / 'chapter.the-founding-of-wutan.md' readStreamDo: [ :eachStream | eachStream contents ])
		equals: '# The founding of Wutan.'.
	self assert: (chapterFolder / 'chapter.the-founding-of-wutan.ston') exists
]

{ #category : 'tests' }
LogosStoreTest >> testSaveToCreatesFullTree [

	| partFolder chapterFolder |
	book saveTo: root.
	self assert: (root / 'book.ston') exists.
	partFolder := root / 'parts' / '01-part-one-origins-and-the-lineage'.
	self assert: partFolder exists.
	self assert: (partFolder / 'resources') exists.
	chapterFolder := partFolder / 'chapters' / '01-the-founding-of-wutan'.
	self assert: (chapterFolder / 'chapter.the-founding-of-wutan.ston') exists.
	self assert: (chapterFolder / 'chapter.the-founding-of-wutan.md') exists.
	self assert: (root / 'characters' / '01-li-shuwen' / 'character.li-shuwen.ston') exists.
	self assert: (root / 'characters' / '02-liu-yunqiao' / 'resources') exists.
	self assert: (root / 'episodes' / '01-founding-of-wutan' / 'episode.founding-of-wutan.ston') exists.
	self assert: (root / 'characters' / '01-li-shuwen' / 'portrait.jpg') exists.
	self assert: (root / 'sources') exists.
	self assert: (root / 'sources') children isEmpty
]

{ #category : 'tests' }
LogosStoreTest >> testSlugsCollapseAccentsAndPunctuation [

	self
		assert: (LogosStore slugFor: 'Li Shuwen, el lanza divina!')
		equals: 'li-shuwen-el-lanza-divina'.
	self
		assert: (LogosStore slugFor: '  La fundación de Wutan ')
		equals: 'la-fundacion-de-wutan'

]
