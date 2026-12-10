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
	                                                                                     root := (FileLocator temp
	                                                                                              / 'logos-store-tests'
	                                                                                              / UUID new asString)
		                                                                                             ensureCreateDirectory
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
	                                                                                     chapter title: 'La fundación de la escuela'.
	                                                                                     chapter text: 'texto renombrado'.
	                                                                                     book saveChapter: chapter.
	                                                                                     chaptersFolder := root / 'parts'
	                                                                                                       /
	                                                                                                       '01-primera-parte-origenes-y-linaje'
	                                                                                                       / 'chapters'.
	                                                                                     newChapterFolder := chaptersFolder
	                                                                                                         /
	                                                                                                         '01-la-fundacion-de-la-escuela'.
	                                                                                     self assert: newChapterFolder exists.
	                                                                                     self
		                                                                                     assert:
		                                                                                     (newChapterFolder
		                                                                                      / 'chapter.la-fundacion-de-la-escuela.md'
			                                                                                      readStreamDo: [ :eachStream |
			                                                                                      eachStream contents ])
		                                                                                     equals: 'texto renombrado'.
	                                                                                     self
		                                                                                     assert:
			                                                                                     (newChapterFolder
			                                                                                      /
			                                                                                      'chapter.la-fundacion-de-la-escuela.ston'
				                                                                                      readStreamDo: [ :eachStream |
				                                                                                      (STON fromStream: eachStream) at: #title ])
		                                                                                     equals: 'La fundación de la escuela'.
	                                                                                     oldChapterFolder := chaptersFolder
	                                                                                                         /
	                                                                                                         '01-la-fundacion-de-wutan'.
	                                                                                     self assert: oldChapterFolder exists.
	                                                                                     self assert: oldChapterFolder isDirectory
]

{ #category : 'tests' }
LogosStoreTest >> testLoadRestoresSourcesWithRelativeReference [

	                                                                                     | loaded |
	                                                                                     (root / 'material') ensureCreateDirectory.
	                                                                                     root / 'material' / 'cronica.md'
		                                                                                     writeStreamDo: [ :eachStream |
		                                                                                     eachStream nextPutAll: 'fuente' ].
	                                                                                     book := LogosBook titled: 'Con fuentes'.
	                                                                                     book addResource: ((LogosResource new
			                                                                                       name: 'Crónica de Cangzhou';
			                                                                                       quote: 'q';
			                                                                                       notes: 'n') sourceReference:
			                                                                                      root / 'material' / 'cronica.md').
	                                                                                     book saveTo: root.
	                                                                                     loaded := LogosBook loadFrom: root.
	                                                                                     self assert: loaded resources size equals: 1.
	                                                                                     self
		                                                                                     assert: loaded resources first name
		                                                                                     equals: 'Crónica de Cangzhou'.
	                                                                                     self
		                                                                                     assert:
		                                                                                     loaded resources first sourceReference
			                                                                                     fullName
		                                                                                     equals:
		                                                                                     (root / 'material' / 'cronica.md') fullName
]

{ #category : 'tests' }
LogosStoreTest >> testRoundTripRestoresStructureRelationsAndOrder [

	                                                                                     | loaded loadedPart loadedEpisode |
	                                                                                     book saveTo: root.
	                                                                                     loaded := LogosBook loadFrom: root.
	                                                                                     self
		                                                                                     assert: loaded title
		                                                                                     equals:
		                                                                                     'Wutan, la escuela de kungfu taiwanesa'.
	                                                                                     self assert: loaded rootFolder notNil.
	                                                                                     self assert: loaded parts size equals: 1.
	                                                                                     loadedPart := loaded parts first.
	                                                                                     self
		                                                                                     assert:
		                                                                                     (loadedPart chapters collect: [ :each |
			                                                                                      each title ]) asArray
		                                                                                     equals:
		                                                                                     #( 'La fundación de Wutan'
		                                                                                        'Li Shuwen, el lanza divina' ).
	                                                                                     self
		                                                                                     assert:
		                                                                                     (loaded characters collect: [ :each |
			                                                                                      each name ]) asArray
		                                                                                     equals: #( 'Li Shuwen' 'Liu Yunqiao' ).
	                                                                                     self
		                                                                                     assert:
		                                                                                     loaded characters first styles asArray
		                                                                                     equals: #( 'Bajiquan' 'Piquaquan' ).
	                                                                                     self assert:
		                                                                                     loaded characters second knownMasters first
		                                                                                     == loaded characters first.
	                                                                                     loadedEpisode := loaded episodes first.
	                                                                                     self
		                                                                                     assert: loadedEpisode title
		                                                                                     equals: 'Fundación de Wutan'.
	                                                                                     self
		                                                                                     assert: loadedEpisode place
		                                                                                     equals: 'Taichung, Taiwán'.
	                                                                                     self assert:
		                                                                                     loadedEpisode participants first
		                                                                                     == loaded characters second
]

{ #category : 'tests' }
LogosStoreTest >> testSaveChapterWritesMarkdownFile [

	                                                                                     | chapter chapterFolder |
	                                                                                     book saveTo: root.
	                                                                                     chapter := book parts first chapters first.
	                                                                                     chapter text: '# La fundación de Wutan.'.
	                                                                                     book saveChapter: chapter.
	                                                                                     chapterFolder := root / 'parts'
	                                                                                                      /
	                                                                                                      '01-primera-parte-origenes-y-linaje'
	                                                                                                      / 'chapters'
	                                                                                                      /
	                                                                                                      '01-la-fundacion-de-wutan'.
	                                                                                     self assert: chapterFolder exists.
	                                                                                     self
		                                                                                     assert:
		                                                                                     (chapterFolder
		                                                                                      / 'chapter.la-fundacion-de-wutan.md'
			                                                                                      readStreamDo: [ :eachStream |
			                                                                                      eachStream contents ])
		                                                                                     equals: '# La fundación de Wutan.'.
	                                                                                     self assert:
		                                                                                     (chapterFolder
		                                                                                      / 'chapter.la-fundacion-de-wutan.ston')
			                                                                                     exists
]

{ #category : 'tests' }
LogosStoreTest >> testSaveToCreatesFullTree [

	                                                                                     | partFolder chapterFolder |
	                                                                                     book saveTo: root.
	                                                                                     self assert: (root / 'book.ston') exists.
	                                                                                     partFolder := root / 'parts'
	                                                                                                   /
	                                                                                                   '01-primera-parte-origenes-y-linaje'.
	                                                                                     self assert: partFolder exists.
	                                                                                     self assert:
		                                                                                     (partFolder / 'resources') exists.
	                                                                                     chapterFolder := partFolder / 'chapters'
	                                                                                                      /
	                                                                                                      '01-la-fundacion-de-wutan'.
	                                                                                     self assert:
		                                                                                     (chapterFolder
		                                                                                      / 'chapter.la-fundacion-de-wutan.ston')
			                                                                                     exists.
	                                                                                     self assert:
		                                                                                     (chapterFolder
		                                                                                      / 'chapter.la-fundacion-de-wutan.md')
			                                                                                     exists.
	                                                                                     self assert:
		                                                                                     (root / 'characters' / '01-li-shuwen'
		                                                                                      / 'character.li-shuwen.ston') exists.
	                                                                                     self assert:
		                                                                                     (root / 'characters' / '02-liu-yunqiao'
		                                                                                      / 'resources') exists.
	                                                                                     self assert:
		                                                                                     (root / 'episodes'
		                                                                                      / '01-fundacion-de-wutan'
		                                                                                      / 'episode.fundacion-de-wutan.ston')
			                                                                                     exists.
	                                                                                     self assert: (root / 'sources') exists.
	                                                                                     self assert:
		                                                                                     (root / 'sources') children isEmpty
]

{ #category : 'tests' }
LogosStoreTest >> testSlugsCollapseAccentsAndPunctuation [

	                                                                                     self
		                                                                                     assert:
		                                                                                     (LogosStore slugFor:
			                                                                                      'Li Shuwen, el lanza divina!')
		                                                                                     equals: 'li-shuwen-el-lanza-divina'.
	                                                                                     self
		                                                                                     assert:
		                                                                                     (LogosStore slugFor:
			                                                                                      '  La fundación de Wutan ')
		                                                                                     equals: 'la-fundacion-de-wutan'
]
