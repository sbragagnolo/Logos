"
I test the LogosCharacter sheet from the outside: the named: factory, the default empty state, styles, known masters and the name-based printing.
"
Class {
	#name : 'LogosCharacterTest',
	#superclass : 'TestCase',
	#category : 'Logos-Tests-Model',
	#package : 'Logos-Tests',
	#tag : 'Model'
}

{ #category : 'tests' }
LogosCharacterTest >> testAddStyle [

	| character |
	character := LogosCharacter named: 'Li Shuwen'.
	character addStyle: 'Bajiquan'.
	self assert: character styles asArray equals: #( 'Bajiquan' )
]

{ #category : 'tests' }
LogosCharacterTest >> testDeadMarkInNames [

	| master |
	master := LogosCharacter named: 'A master'.
	self assert: master displayName equals: 'A master'.
	master deathDate: '1934'.
	self assert: master displayName equals: 'A master †'
]

{ #category : 'tests' }
LogosCharacterTest >> testDefaults [

	| character |
	character := LogosCharacter named: 'Li Shuwen'.
	self
		assert: character birthDate equals: '';
		assert: character birthPlace equals: '';
		assert: character deathDate equals: '';
		assert: character deathPlace equals: '';
		assert: character styles isEmpty;
		assert: character knownMasters isEmpty
]

{ #category : 'tests' }
LogosCharacterTest >> testKnowsMaster [

	| character master |
	character := LogosCharacter named: 'Liu Yunqiao'.
	master := LogosCharacter named: 'Li Shuwen'.
	character knowsMaster: master.
	self assert: character knownMasters asArray equals: { master }
]

{ #category : 'tests' }
LogosCharacterTest >> testNamedFactory [

	self assert: (LogosCharacter named: 'Li Shuwen') name equals: 'Li Shuwen'
]

{ #category : 'tests' }
LogosCharacterTest >> testPortraitUrlDefaultsToEmpty [

	| master |
	master := LogosCharacter named: 'A master'.
	self assert: master portraitUrl isEmpty.
	master portraitUrl: 'https://example.org/photo.jpg'.
	self assert: master portraitUrl equals: 'https://example.org/photo.jpg'
]

{ #category : 'tests' }
LogosCharacterTest >> testPrintStringShowsName [

	self assert: (LogosCharacter named: 'Li Shuwen') printString equals: 'Li Shuwen'
]
