"
I verify the Wutan factory: the seed book enriched with the full lineage of characters, the biographies and styles, and every story episode of the school.
"
Class {
	#name : 'LogosWutanFactoryTest',
	#superclass : 'TestCase',
	#category : 'Logos-Tests',
	#package : 'Logos-Tests'
}

{ #category : 'tests' }
LogosWutanFactoryTest >> testAdamHsuEpisodesLinkHim [

	| book |
	book := LogosBook newWutanFull.
	self assert:
		(((book episodeTitled: 'Visits to the American and Japanese branches' ifAbsent: [ nil ]) participants collect: [ :each |
			  each name ]) includes: 'Liu Yunqiao').
	self assert:
		(((book episodeTitled: 'The Wutan presidencies after Liu Yunqiao' ifAbsent: [ nil ]) participants collect: [ :each | each name ])
			 includes: 'Adam Hsu')
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testChinaEpisodesLinkParticipants [

	| book participantNames training |
	book := LogosBook newWutanFull.
	training := book episodeTitled: 'The training at the Liu estate' ifAbsent: [ nil ].
	participantNames := training participants collect: [ :each | each name ].
	self assert: (participantNames includes: 'Li Shuwen').
	self assert: (participantNames includes: 'Liu Yunqiao').
	participantNames := (book episodeTitled: 'Death of Li Shuwen' ifAbsent: [ nil ]) participants collect: [ :each | each name ].
	self assert: (participantNames includes: 'Li Shuwen').
	self assert: (participantNames includes: 'Huo Diange')
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testDeadCharactersCarryTheDagger [

	| book |
	book := LogosBook newWutanFull.
	self assert: (book characterNamed: 'Li Shuwen' ifAbsent: [ nil ]) displayName equals: 'Li Shuwen †'.
	self assert: (book characterNamed: 'Liu Yunqiao' ifAbsent: [ nil ]) displayName equals: 'Liu Yunqiao †'.
	self assert: (book characterNamed: 'Su Yuchang' ifAbsent: [ nil ]) displayName equals: 'Su Yuchang †'.
	self assert: (book characterNamed: 'Adam Hsu' ifAbsent: [ nil ]) displayName equals: 'Adam Hsu'
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testDeathOfLiuYunqiaoEpisode [

	| book |
	book := LogosBook newWutanFull.
	self assert: (book episodeTitled: 'Death of Liu Yunqiao' ifAbsent: [ nil ]) date equals: '1992-01-24'
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testEpisodeContextAndImpactSetters [

	| episode |
	episode := (LogosEpisode titled: 'Episodio de prueba para campos')
		           narration: 'Narración de prueba.';
		           context: 'Invasión japonesa';
		           impact: 'La tradición cruzó el mar';
		           date: '1937';
		           place: 'Shanghai'.
	self assert: episode narration equals: 'Narración de prueba.'.
	self assert: episode context equals: 'Invasión japonesa'.
	self assert: episode impact equals: 'La tradición cruzó el mar'.
	self assert: episode date equals: '1937'.
	self assert: episode place equals: 'Shanghai'
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testEveryCharacterHasABiographyCitingSources [

	| book |
	book := LogosBook newWutanFull.
	book characters do: [ :each |
			self assert: each biography notEmpty description: 'missing biography for ' , each name.
			self assert: (each biography includesSubstring: 'Source') description: 'missing source citation for ' , each name ]
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testEveryEpisodeHasAMapUrl [

	| book |
	book := LogosBook newWutanFull.
	book episodes do: [ :each |
		self assert: (each mapUrl includesSubstring: 'google.com/maps') description: 'missing map in ' , each title ]
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testEveryEpisodeHasDateYearPlaceAndCoordinates [

	| book |
	book := LogosBook newWutanFull.
	book episodes do: [ :each |
			self assert: each date notEmpty description: 'missing date in ' , each title.
			self assert: each dateYear notNil description: 'missing Gregorian year in ' , each title.
			self assert: each place notEmpty description: 'missing place in ' , each title.
			self assert: each hasCoordinates description: 'missing coordinates in ' , each title ]
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testFactoriesProduceIndependentBooks [

	| first second |
	first := LogosBook newWutanFull.
	second := LogosBook newWutanFull.
	self deny: first identicalTo: second.
	self assert: first characters size equals: second characters size.
	self assert: first episodes size equals: second episodes size.
	self deny: (second characters includes: first characters first)
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testFactoryAddsAllTheStoryEpisodes [

	| book episodeTitles |
	book := LogosBook newWutanFull.
	episodeTitles := book episodes collect: [ :each | each title ].
	#( 'Founding of Wutan' 'Liu Yunqiao becomes disciple of Li Shuwen' 'The training at the Liu estate'
	   'Travels in Shandong and the Little Overlord' 'Death of Li Shuwen' 'Liu Yunqiao arrives in Taiwan'
	   'The Wutan generations' 'Death of Liu Yunqiao' 'Wutan opens in Anchorage, Alaska' 'Wu Tan USA is founded in New Jersey'
	   'Wutan UK opens in Southampton' 'Wutan Japan opens in Tokyo' 'Caracas: the magic dragon and the Pachimen Institute'
	   'Pachi Tanglang reaches Spain' 'The World Wu Tan Kuoshu Federation' 'The styles practiced at Wutan' ) do: [ :each |
		self assert: (episodeTitles includes: each) ].
	self assert: book episodes size equals: 29
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testFactoryAddsTheLineageCharacters [

	| book names |
	book := LogosBook newWutanFull.
	names := book characters collect: [ :each | each name ].
	#( 'Huo Diange' 'Zhang Xiangsan' 'Adam Hsu' 'Lin Zhongxi' 'Su Yuchang' 'Dai Shizhe' 'Masaru Oyanagi' 'Kurt Wong' 'Chen Changlin'
	   'They Soon Tuan' 'Andy Lianto' ) do: [ :each | self assert: (names includes: each) ]
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testFactoryBuildsOnTheSeedBook [

	| book |
	book := LogosBook newWutanFull.
	self assert: book title equals: 'Wutan, a school of Taiwanese kung fu'.
	self deny: (book episodeTitled: 'Founding of Wutan' ifAbsent: [ nil ]) isNil.
	self assert: book characters size equals: 29.
	self assert: (book characterNamed: 'Li Shuwen' ifAbsent: [ nil ]) name equals: 'Li Shuwen'
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testFoundingEpisodeGainsNarration [

	| book founding |
	book := LogosBook newWutanFull.
	founding := book episodeTitled: 'Founding of Wutan' ifAbsent: [ nil ].
	self deny: founding isNil.
	self assert: (founding narration includesSubstring: '1971').
	self assert: (founding narration includesSubstring: 'Taipei')
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testFullBookSavesAndReloadsFromFolder [

	| storeRoot loaded fullBook |
	storeRoot := (FileLocator temp / 'logos-full-book-tests' / UUID new asString) ensureCreateDirectory.
	[
		fullBook := LogosBook newWutanFull.
		self assert: fullBook resources notEmpty.
		fullBook saveTo: storeRoot.
		loaded := LogosBook loadFrom: storeRoot.
		self assert: loaded resources size equals: 26.
		self assert: loaded characters size equals: 29.
		self assert: loaded episodes size equals: 29.
		self assert: loaded parts size equals: 2.
		self assert: ((loaded characters collect: [ :each | each name ]) includes: 'Andy Lianto').
		self assert: ((loaded episodes collect: [ :each | each title ]) includes: 'Wutan opens in Anchorage, Alaska').
		loaded episodes do: [ :each | self assert: each hasCoordinates ].
		self
			assert: ((storeRoot / 'characters') children count: [ :eachFolder |
					 eachFolder children anySatisfy: [ :eachFile | eachFile basename beginsWith: 'portrait.' ] ])
			equals: 10.
		loaded characters do: [ :each | self assert: each biography notEmpty ] ] ensure: [ storeRoot ensureDeleteAll ]
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testGeneracionesEpisodeLinksTheFirstStudents [

	| book names |
	book := LogosBook newWutanFull.
	names := (book episodeTitled: 'The Wutan generations' ifAbsent: [ nil ]) participants collect: [ :each | each name ].
	self assert: (names includes: 'Liu Yunqiao').
	self assert: (names includes: 'Adam Hsu').
	self assert: (names includes: 'Su Yuchang').
	self assert: (names includes: 'Dai Shizhe')
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testKnowsMasterStoresTheMentorReference [

	| master student |
	master := LogosCharacter named: 'Maestro de prueba'.
	student := LogosCharacter named: 'Alumno de prueba'.
	student knowsMaster: master.
	self assert: student knownMasters asArray equals: (Array with: master)
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testLineageCharactersAcknowledgeTheirMasters [

	| book liuYunqiao liShuwen |
	book := LogosBook newWutanFull.
	liuYunqiao := book characterNamed: 'Liu Yunqiao' ifAbsent: [ nil ].
	liShuwen := book characterNamed: 'Li Shuwen' ifAbsent: [ nil ].
	self assert: ((book characterNamed: 'Adam Hsu' ifAbsent: [ nil ]) knownMasters includes: liuYunqiao).
	self assert: ((book characterNamed: 'Lin Zhongxi' ifAbsent: [ nil ]) knownMasters includes: liuYunqiao).
	self assert: ((book characterNamed: 'Su Yuchang' ifAbsent: [ nil ]) knownMasters includes: liuYunqiao).
	self assert:
		((book characterNamed: 'Kurt Wong' ifAbsent: [ nil ]) knownMasters includes:
			 (book characterNamed: 'Su Yuchang' ifAbsent: [ nil ])).
	self assert: ((book characterNamed: 'Masaru Oyanagi' ifAbsent: [ nil ]) knownMasters includes: liuYunqiao).
	self assert: ((book characterNamed: 'Huo Diange' ifAbsent: [ nil ]) knownMasters includes: liShuwen)
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testLookupHelpersReturnAbsentForUnknownNames [

	| book |
	book := LogosBook newWutanFull.
	self assert: (book characterNamed: 'Personaje inexistente de prueba' ifAbsent: [ #desconocido ]) equals: #desconocido.
	self assert: (book episodeTitled: 'Episodio inexistente de prueba' ifAbsent: [ #desconocido ]) equals: #desconocido
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testSchoolsPartDocumentsTheWorldwideCenters [

	| book schoolPart chapterTitles |
	book := LogosBook newWutanFull.
	schoolPart := book parts detect: [ :each | each title beginsWith: 'Part two' ] ifNone: [ nil ].
	self deny: schoolPart isNil.
	chapterTitles := schoolPart chapters collect: [ :each | each title ].
	#( 'The schools in Taiwan' 'The schools in the United States' 'The schools in Canada' 'The school in the United Kingdom'
	   'The schools in Europe' 'The schools in Asia' 'The schools in Latin America and the Caribbean'
	   'The schools in the Pacific' ) do: [ :each | self assert: (chapterTitles includes: each) ].
	schoolPart chapters do: [ :each |
		self assert: ((each text includesSubstring: 'Source') and: [ each text includesSubstring: 'maps/search' ]) ]
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testSeedCharactersCarryBiographies [

	| book |
	book := LogosBook newWutanFull.
	self assert: ((book characterNamed: 'Li Shuwen' ifAbsent: [ nil ]) biography includesSubstring: 'Divine Spear').
	self assert:
		((book characterNamed: 'Liu Yunqiao' ifAbsent: [ nil ]) biography includesSubstring: 'Wu Tan Guoshu Promotion Center').
	self assert: ((book characterNamed: 'Liu Yunqiao' ifAbsent: [ nil ]) biography includesSubstring: '1949')
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testSeedCharactersGainNewStyles [

	| book |
	book := LogosBook newWutanFull.
	self assert: ((book characterNamed: 'Li Shuwen' ifAbsent: [ #(  ) ]) styles includes: 'Liuhe Daqiang long spear').
	self assert: ((book characterNamed: 'Liu Yunqiao' ifAbsent: [ #(  ) ]) styles includes: 'Baguazhang')
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testSourcesAreRecordedAsResources [

	| book |
	book := LogosBook newWutanFull.
	self deny: book resources isEmpty.
	book resources do: [ :each |
			self assert: each sourceReference notEmpty.
			self assert: (each sourceReference beginsWith: 'http') ]
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testStyleEpisodeDescribesTheThreeStyles [

	| book narration |
	book := LogosBook newWutanFull.
	narration := (book episodeTitled: 'The styles practiced at Wutan' ifAbsent: [ nil ]) narration.
	self assert: (narration includesSubstring: 'Bajiquan').
	self assert: (narration includesSubstring: 'Piguazhang').
	self assert: (narration includesSubstring: 'Baguazhang')
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testTaiwanArrivalEpisode [

	| book arrival |
	book := LogosBook newWutanFull.
	arrival := book episodeTitled: 'Liu Yunqiao arrives in Taiwan' ifAbsent: [ nil ].
	self assert: arrival date equals: '1949'.
	self assert: ((arrival participants collect: [ :each | each name ]) includes: 'Liu Yunqiao')
]
