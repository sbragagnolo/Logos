"
I am a test loop: I answer plannedResponses (dictionaries as LLM answers) one per processState: call and record the states received, so pipeline tests run deterministically without a language model. I am defined here as support for Verne-Logos tests.
"
Class {
	#name : 'VerneLoopStub',
	#superclass : 'Verne',
	#instVars : [
		'plannedResponses',
		'seenStates'
	],
	#category : 'Verne-Logos-Testing',
	#package : 'Verne-Logos',
	#tag : 'Testing'
}

{ #category : 'looping' }
VerneLoopStub >> askLlm: aPrompt [

	^ plannedResponses
		ifNotEmpty: [ plannedResponses removeFirst ]
		ifEmpty: [ Dictionary new
			add: 'response' -> '{"action": "nothing_relevant", "target": "", "value": ""}';
			yourself ]

]

{ #category : 'looping' }
VerneLoopStub >> dispatchAction: aCollection [

	| normalizedActionDict |
	normalizedActionDict := Dictionary new.
	aCollection keysAndValuesDo: [ :eachKey :eachValue | normalizedActionDict at: eachKey asSymbol put: eachValue asString ].
	^ super dispatchAction: normalizedActionDict
]

{ #category : 'initializing' }
VerneLoopStub >> initialize [

	super initialize.
	plannedResponses := OrderedCollection new.
	seenStates := OrderedCollection new.
	maxIterations := 3.
	currentIteration := 0.
	llmUrl := 'stub://llm'.
	modelName := 'stub'.
	toolRegistry := VerneToolRegistry new.
	history := OrderedCollection new

]

{ #category : 'looping' }
VerneLoopStub >> loopOnState: aState [

	seenStates add: aState.
	^ super loopOnState: aState

]

{ #category : 'accessing' }
VerneLoopStub >> plannedResponses [

	^ plannedResponses

]

{ #category : 'accessing' }
VerneLoopStub >> plannedResponses: anOrderedCollection [
	plannedResponses := anOrderedCollection

]

{ #category : 'accessing' }
VerneLoopStub >> seenStates [

	^ seenStates

]
