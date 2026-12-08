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
LogosEpisodeTest >> testTitledFactory [

	self assert: (LogosEpisode titled: 'Fundación de Wutan') title equals: 'Fundación de Wutan'
]
