"
I test the LogosBook model from the outside: default state, titles, adding parts, characters, episodes and resources, the treeChildren contract per level and the complete Wutan seed (lineage, characters, founding episode and no resources).
"
Class {
	#name : 'LogosBookTest',
	#superclass : 'TestCase',
	#category : 'Logos-Tests-Model',
	#package : 'Logos-Tests',
	#tag : 'Model'
}

{ #category : 'tests' }
LogosBookTest >> testAddCharacter [

	| book character |
	book := LogosBook titled: 'Mi libro'.
	character := LogosCharacter named: 'Li Shuwen'.
	book addCharacter: character.
	self assert: book characters asArray equals: { character }
]

{ #category : 'tests' }
LogosBookTest >> testAddEpisode [

	| book episode |
	book := LogosBook titled: 'Mi libro'.
	episode := LogosEpisode titled: 'Un evento'.
	book addEpisode: episode.
	self assert: book episodes asArray equals: { episode }
]

{ #category : 'tests' }
LogosBookTest >> testAddPart [

	| book part |
	book := LogosBook titled: 'Mi libro'.
	part := LogosPart new title: 'Primera parte'.
	book addPart: part.
	self assert: book parts asArray equals: { part }
]

{ #category : 'tests' }
LogosBookTest >> testAddResource [

	| book resource |
	book := LogosBook titled: 'Mi libro'.
	resource := LogosResource new name: 'Crónica de Cangzhou'.
	book addResource: resource.
	self assert: book resources asArray equals: { resource }
]

{ #category : 'tests' }
LogosBookTest >> testChapterTreeChildrenIsEmpty [

	self assert: LogosChapter new treeChildren isEmpty
]

{ #category : 'tests' }
LogosBookTest >> testDefaultCollectionsAreEmpty [

	| book |
	book := LogosBook new.
	self
		assert: book parts isEmpty;
		assert: book characters isEmpty;
		assert: book episodes isEmpty;
		assert: book resources isEmpty
]

{ #category : 'tests' }
LogosBookTest >> testDefaultTitle [

	self assert: LogosBook new title equals: 'Sin título'
]

{ #category : 'tests' }
LogosBookTest >> testInMemoryBookSavesToDiskWithDefaultFolder [

	| tempFolder inMemoryBook |
	tempFolder := (FileLocator temp / 'logos-book-default-tests' / UUID new asString) ensureCreateDirectory.
	[
		LogosBook defaultBooksFolder: tempFolder.
		inMemoryBook := LogosBook newWutan.
		inMemoryBook saveCharacter: inMemoryBook characters first.
		self assert: inMemoryBook rootFolder notNil.
		self assert: (inMemoryBook rootFolder / 'characters' / '01-li-shuwen') exists.
		self assert: (inMemoryBook rootFolder pathString beginsWith: tempFolder pathString) ] ensure: [
			inMemoryBook rootFolder ifNotNil: [ :rootFolder | rootFolder ensureDeleteAll ].
			LogosBook defaultBooksFolder: nil ]
]

{ #category : 'tests' }
LogosBookTest >> testPartTreeChildrenAnswersChapters [

	| chapter part |
	part := LogosPart new title: 'Primera parte'.
	chapter := LogosChapter new title: 'Capítulo uno'.
	part addChapter: chapter.
	self assert: part treeChildren asArray equals: { chapter }
]

{ #category : 'tests' }
LogosBookTest >> testSeedChapterTitles [

	| seed |
	seed := LogosBook newWutan.
	self
		assert: (seed parts first chapters collect: #title) asArray
		equals: #( 'The founding of Wutan' 'Li Shuwen, the divine spear' )
]

{ #category : 'tests' }
LogosBookTest >> testSeedCharacters [

	| seed |
	seed := LogosBook newWutan.
	self assert: (seed characters collect: #name) asArray equals: #( 'Li Shuwen' 'Liu Yunqiao' )
]

{ #category : 'tests' }
LogosBookTest >> testSeedEpisodeAndParticipant [

	| episode seed liuYunqiao |
	seed := LogosBook newWutan.
	episode := seed episodes first.
	liuYunqiao := seed characters second.
	self
		assert: episode title equals: 'Founding of Wutan';
		assert: episode date equals: 'June 1971';
		assert: episode dateYear equals: '1971';
		assert: episode place equals: 'Jilin Road, Taipei, Taiwan';
		assert: episode hasCoordinates;
		assert: episode participants asArray equals: { liuYunqiao }
]

{ #category : 'tests' }
LogosBookTest >> testSeedHasNoResources [

	self assert: LogosBook newWutan resources isEmpty
]

{ #category : 'tests' }
LogosBookTest >> testSeedHasOnePartWithTwoChapters [

	| seed |
	seed := LogosBook newWutan.
	self
		assert: seed parts size equals: 1;
		assert: seed parts first title equals: 'Part one: origins and the lineage';
		assert: seed parts first chapters size equals: 2
]

{ #category : 'tests' }
LogosBookTest >> testSeedLiShuwenDatesAndStyles [

	| liShuwen |
	liShuwen := LogosBook newWutan characters first.
	self
		assert: liShuwen birthDate equals: '1862 (some sources 1864)';
		assert: liShuwen birthPlace equals: 'Wangnanliang Village, Cangzhou, Hebei';
		assert: liShuwen deathDate equals: '1934';
		assert: liShuwen portraitUrl notEmpty;
		assert: liShuwen isDead;
		assert: liShuwen displayName equals: 'Li Shuwen †';
		assert: liShuwen styles asArray equals: #( 'Bajiquan' 'Piguazhang' )
]

{ #category : 'tests' }
LogosBookTest >> testSeedLiuYunqiaoDatesAndStyles [

	| liuYunqiao |
	liuYunqiao := LogosBook newWutan characters second.
	self
		assert: liuYunqiao birthDate equals: '1909';
		assert: liuYunqiao birthPlace equals: 'Jibeitou Village, Cangzhou, Hebei';
		assert: liuYunqiao deathDate equals: '1992-01-24';
		assert: liuYunqiao portraitUrl notEmpty;
		assert: liuYunqiao isDead;
		assert: liuYunqiao styles size >= 2
]

{ #category : 'tests' }
LogosBookTest >> testSeedLiuYunqiaoKnowsLiShuwen [

	| seed liShuwen liuYunqiao |
	seed := LogosBook newWutan.
	liShuwen := seed characters first.
	liuYunqiao := seed characters second.
	self assert: liuYunqiao knownMasters asArray equals: { liShuwen }
]

{ #category : 'tests' }
LogosBookTest >> testSeedTitle [

	self assert: LogosBook newWutan title equals: 'Wutan, a school of Taiwanese kung fu'
]

{ #category : 'tests' }
LogosBookTest >> testTitled [

	self assert: (LogosBook titled: 'Mi libro') title equals: 'Mi libro'
]

{ #category : 'tests' }
LogosBookTest >> testTreeChildrenAnswersParts [

	| book part |
	book := LogosBook titled: 'Mi libro'.
	part := LogosPart new title: 'Primera parte'.
	book addPart: part.
	self assert: book treeChildren asArray equals: { part }
]
