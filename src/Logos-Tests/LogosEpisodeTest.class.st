"
I test the LogosEpisode model from the outside: the titled: factory, the default partial-data state (empty Strings), participants and the flat setters.
"
Class {
	#name : 'LogosEpisodeTest',
	#superclass : 'TestCase',
	#category : 'Logos-Tests-Model',
	#package : 'Logos-Tests',
	#tag : 'Model'
}

{ #category : 'tests' }
LogosEpisodeTest >> testAddParticipant [

	| episode liuYunqiao |
	episode := LogosEpisode titled: 'Fundación de Wutan'.
	liuYunqiao := LogosCharacter named: 'Liu Yunqiao'.
	episode addParticipant: liuYunqiao.
	self assert: episode participants asArray equals: { liuYunqiao }
]

{ #category : 'tests' }
LogosEpisodeTest >> testCoordinatesDefaultToEmpty [

	| episode |
	episode := LogosEpisode titled: 'A duel'.
	self
		assert: episode latitude isEmpty;
		assert: episode longitude isEmpty;
		deny: episode hasCoordinates
]

{ #category : 'tests' }
LogosEpisodeTest >> testDateYearReadsApproximateDates [

	| episode |
	episode := LogosEpisode titled: 'A duel'.
	self assert: episode dateYear isNil.
	episode date: 'circa 1936'.
	self assert: episode dateYear equals: '1936'.
	episode date: '1987-11-29'.
	self assert: episode dateYear equals: '1987'
]

{ #category : 'tests' }
LogosEpisodeTest >> testDefaults [

	| episode |
	episode := LogosEpisode titled: 'Fundación de Wutan'.
	self
		assert: episode date equals: '';
		assert: episode place equals: '';
		assert: episode context equals: '';
		assert: episode impact equals: '';
		assert: episode participants isEmpty
]

{ #category : 'tests' }
LogosEpisodeTest >> testDisplayNameStartsWithTheYear [

	| episode |
	episode := LogosEpisode titled: 'Founding of Wutan'.
	episode date: 'June 1971'.
	self assert: episode displayName equals: '1971 · Founding of Wutan'
]

{ #category : 'tests' }
LogosEpisodeTest >> testMapUrlFallsBackToThePlace [

	| episode |
	episode := LogosEpisode titled: 'A duel'.
	self assert: episode mapUrl isNil.
	episode place: 'Tianjin, China'.
	self assert: (episode mapUrl endsWith: 'Tianjin,+China').
	episode
		latitude: '39.1256';
		longitude: '117.1902'.
	self assert: (episode mapUrl endsWith: '39.1256,117.1902').
	episode latitude: ''.
	self assert: (episode mapUrl endsWith: 'Tianjin,+China')
]

{ #category : 'tests' }
LogosEpisodeTest >> testTitledFactory [

	self assert: (LogosEpisode titled: 'Fundación de Wutan') title equals: 'Fundación de Wutan'
]
