"
I am a local tool of the VerneLogosProvider: my name is the action the LLM requests, my prompting is the sentence describing when to use me, and my action block receives the action dictionary (action, target, value) and applies the change on the Logos book.
"
Class {
	#name : 'VerneLogosTool',
	#superclass : 'Object',
	#instVars : [
		'name',
		'prompting',
		'actionBlock'
	],
	#category : 'Verne-Logos-Core',
	#package : 'Verne-Logos',
	#tag : 'Core'
}

{ #category : 'accessing' }
VerneLogosTool >> actionBlock [

	^ actionBlock

]

{ #category : 'accessing' }
VerneLogosTool >> actionBlock: aBlock [
	actionBlock := aBlock

]

{ #category : 'dispatching' }
VerneLogosTool >> dispatchAction: anActionDictionary [

	| normalizedActionDict |
	normalizedActionDict := Dictionary new.
	anActionDictionary keysAndValuesDo: [ :eachKey :eachValue |
		normalizedActionDict at: (eachKey asSymbol) put: (eachValue asString) ].
	^ actionBlock value: normalizedActionDict

]

{ #category : 'accessing' }
VerneLogosTool >> name [

	^ name

]

{ #category : 'accessing' }
VerneLogosTool >> name: aString [
	name := aString

]

{ #category : 'accessing' }
VerneLogosTool >> prompting [

	^ prompting

]

{ #category : 'accessing' }
VerneLogosTool >> prompting: aString [
	prompting := aString

]
