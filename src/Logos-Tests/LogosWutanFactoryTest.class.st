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
LogosWutanFactoryTest >> testChinaEpisodesLinkParticipants [

	| book participantNames entrenamiento otros |
	book := LogosBook newWutanFull.
	entrenamiento := book episodeTitled: 'El entrenamiento en la hacienda Liu' ifAbsent: [ nil ].
	participantNames := entrenamiento participants collect: [ :each | each name ].
	self assert: (participantNames includes: 'Li Shuwen').
	self assert: (participantNames includes: 'Liu Yunqiao').
	otros := book episodeTitled: 'Los otros estudiantes de Li Shuwen' ifAbsent: [ nil ].
	participantNames := otros participants collect: [ :each | each name ].
	self assert: (participantNames includes: 'Li Shuwen').
	self assert: (participantNames includes: 'Huo Diange')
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
	#( 'Fundación de Wutan' 'El entrenamiento en la hacienda Liu' 'La inclusión en el ejército' 'La época de la revolución'
	   'Los otros estudiantes de Li Shuwen' 'La llegada a Taiwán' 'Las generaciones de Wutan' 'La revista Wutan' 'Wutan como escuela'
	   'El fallecimiento de Liu Yunqiao' 'El viaje de Xu Ji a Estados Unidos' 'La escuela de Xu Ji' 'Los estilos que se practican en Wutan' )
		do: [ :each | self assert: (episodeTitles includes: each) ].
	self assert: book episodes size equals: 13
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testFactoryAddsTheLineageCharacters [

	| book names |
	book := LogosBook newWutanFull.
	names := book characters collect: [ :each | each name ].
	#( 'Huo Diange' 'Xu Ji' 'Lin Zhongxi' 'Su Yuchang' ) do: [ :each | self assert: (names includes: each) ]
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testFactoryBuildsOnTheSeedBook [

	| book |
	book := LogosBook newWutanFull.
	self assert: book title equals: 'Wutan, la escuela de kungfu taiwanesa'.
	self deny: (book episodeTitled: 'Fundación de Wutan' ifAbsent: [ nil ]) isNil.
	self assert: book characters size equals: 6.
	self assert: (book characterNamed: 'Li Shuwen' ifAbsent: [ nil ]) name equals: 'Li Shuwen'
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testFallecimientoEpisode [

	| book |
	book := LogosBook newWutanFull.
	self assert: (book episodeTitled: 'El fallecimiento de Liu Yunqiao' ifAbsent: [ nil ]) date equals: '1992'
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testFoundingEpisodeGainsNarration [

	| book founding |
	book := LogosBook newWutanFull.
	founding := book episodeTitled: 'Fundación de Wutan' ifAbsent: [ nil ].
	self deny: founding isNil.
	self assert: (founding narration includesSubstring: 'Taichung')
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testGeneracionesEpisodeLinksTheFirstStudents [

	| book names |
	book := LogosBook newWutanFull.
	names := (book episodeTitled: 'Las generaciones de Wutan' ifAbsent: [ nil ]) participants collect: [ :each | each name ].
	self assert: (names includes: 'Liu Yunqiao').
	self assert: (names includes: 'Xu Ji').
	self assert: (names includes: 'Lin Zhongxi').
	self assert: (names includes: 'Su Yuchang')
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
	self assert: ((book characterNamed: 'Xu Ji' ifAbsent: [ nil ]) knownMasters includes: liuYunqiao).
	self assert: ((book characterNamed: 'Lin Zhongxi' ifAbsent: [ nil ]) knownMasters includes: liuYunqiao).
	self assert: ((book characterNamed: 'Su Yuchang' ifAbsent: [ nil ]) knownMasters includes: liuYunqiao).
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
LogosWutanFactoryTest >> testSeedCharactersCarryBiographies [

	| book |
	book := LogosBook newWutanFull.
	self assert: ((book characterNamed: 'Li Shuwen' ifAbsent: [ nil ]) biography includesSubstring: 'Lanza Divina').
	self assert: ((book characterNamed: 'Liu Yunqiao' ifAbsent: [ nil ]) biography includesSubstring: 'Wutan').
	self assert: ((book characterNamed: 'Liu Yunqiao' ifAbsent: [ nil ]) biography includesSubstring: '1949')
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testSeedCharactersGainNewStyles [

	| book |
	book := LogosBook newWutanFull.
	self assert: ((book characterNamed: 'Li Shuwen' ifAbsent: [ #(  ) ]) styles includes: 'Lanza (Qiang)').
	self assert: ((book characterNamed: 'Liu Yunqiao' ifAbsent: [ #(  ) ]) styles includes: 'Baguazhang')
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testStyleEpisodeDescribesTheThreeStyles [

	| book narration |
	book := LogosBook newWutanFull.
	narration := (book episodeTitled: 'Los estilos que se practican en Wutan' ifAbsent: [ nil ]) narration.
	self assert: (narration includesSubstring: 'Bajiquan').
	self assert: (narration includesSubstring: 'Piquaquan').
	self assert: (narration includesSubstring: 'Baguazhang')
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testTaiwanArrivalEpisode [

	| book llegada |
	book := LogosBook newWutanFull.
	llegada := book episodeTitled: 'La llegada a Taiwán' ifAbsent: [ nil ].
	self assert: llegada date equals: '1949'.
	self assert: ((llegada participants collect: [ :each | each name ]) includes: 'Liu Yunqiao')
]

{ #category : 'tests' }
LogosWutanFactoryTest >> testXuJiEpisodesLinkHim [

	| book |
	book := LogosBook newWutanFull.
	self assert:
		(((book episodeTitled: 'El viaje de Xu Ji a Estados Unidos' ifAbsent: [ nil ]) participants collect: [ :each | each name ])
			 includes: 'Xu Ji').
	self assert:
		(((book episodeTitled: 'La escuela de Xu Ji' ifAbsent: [ nil ]) participants collect: [ :each | each name ]) includes: 'Xu Ji')
]
