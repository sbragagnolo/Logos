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

	plannedResponses isEmpty
		ifTrue: [
			^ Dictionary new
				add: 'sin_response' -> '(respuesta sin clave response)';
				yourself ].
	^ plannedResponses removeFirst

]

{ #category : 'accessing' }
VerneLoopStub >> asynchronous [

	^ false

]

{ #category : 'accessing' }
VerneLoopStub >> asynchronous: aBoolean [
	"los stubs corren siempre sincronos"

]

{ #category : 'looping' }
VerneLoopStub >> dispatchAction: aCollection [
	"Normalize string keys into symbols before dispatching; tolereates nil actions."

	| normalizedActionDict |
	aCollection ifNil: [ ^ super dispatchAction: nil ].
	(Smalltalk globals at: #ZzzVerneTrace ifAbsentPut: [ OrderedCollection new ]) add: 'stub dispatch keys: ' , (aCollection keys printString).
	normalizedActionDict := Dictionary new.
	aCollection keysAndValuesDo: [ :eachKey :eachValue |
		normalizedActionDict at: (eachKey asSymbol) put: (eachValue asString) ].
	(Smalltalk globals at: #ZzzVerneTrace) add: 'stub normalized: ' , (normalizedActionDict printString).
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
