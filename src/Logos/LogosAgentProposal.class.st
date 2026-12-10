"
I am the structured result of an agent analysis: collections of LogosEntityProposal for characters and episodes. Applying me on a book yields every touched entity so the caller can flush them to disk.
"
Class {
	#name : 'LogosAgentProposal',
	#superclass : 'Object',
	#instVars : [
		'characterProposals',
		'episodeProposals'
	],
	#category : 'Logos-Agent',
	#package : 'Logos',
	#tag : 'Agent'
}

{ #category : 'helpers' }
LogosAgentProposal class >> arrayAt: aKeySymbol in: aDictionary [
	"Answer the array stored under aKeySymbol (symbol or string key), empty when missing."

	| value |
	value := self valueOf: aKeySymbol in: aDictionary ifAbsent: [ #(  ) ].
	^ (value respondsTo: #asArray)
		ifTrue: [ value asArray ]
		ifFalse: [ #(  ) ]

]

{ #category : 'instance creation' }
LogosAgentProposal class >> forDictionary: aDictionary [

	^ self new
		characterProposals: (((self arrayAt: #characterProposals in: aDictionary) collect: [ :eachElement | LogosEntityProposal forDictionary: eachElement kind: #character ]) asArray);
		episodeProposals: (((self arrayAt: #episodeProposals in: aDictionary) collect: [ :eachElement | LogosEntityProposal forDictionary: eachElement kind: #episode ]) asArray);
		yourself

]

{ #category : 'helpers' }
LogosAgentProposal class >> normalizeDictionary: aDictionary orEmpty: ignoredArgument [
	                                                                                     "Answer a dictionary with symbol keys; empty when the input is not a dictionary."

	                                                                                     | normalized |
	                                                                                     aDictionary isDictionary ifFalse: [
		                                                                                     ^ Dictionary new ].
	                                                                                     normalized := Dictionary new.
	                                                                                     aDictionary keysAndValuesDo: [
		                                                                                     :eachKey
		                                                                                     :eachValue |
		                                                                                     normalized
			                                                                                     at: eachKey asSymbol
			                                                                                     put: eachValue ].
	                                                                                     ^ normalized
]

{ #category : 'helpers' }
LogosAgentProposal class >> valueOf: aKeySymbol in: aDictionary ifAbsent: aBlock [

	(aDictionary includesKey: aKeySymbol)
		ifTrue: [ ^ aDictionary at: aKeySymbol ].
	(aDictionary includesKey: (aKeySymbol asString))
		ifTrue: [ ^ aDictionary at: (aKeySymbol asString) ].
	^ aBlock value

]

{ #category : 'protocol' }
LogosAgentProposal >> applyOn: aLogosBook [
	"Create or update the proposed entities and answer every touched entity."

	| touched |
	touched := OrderedCollection new.
	characterProposals do: [ :eachProposal |
		touched addAll: (eachProposal applyOn: aLogosBook) ].
	episodeProposals do: [ :eachProposal |
		touched addAll: (eachProposal applyOn: aLogosBook) ].
	^ touched

]

{ #category : 'accessing' }
LogosAgentProposal >> characterProposals [

	^ characterProposals

]

{ #category : 'accessing' }
LogosAgentProposal >> characterProposals: anArray [
	characterProposals := anArray

]

{ #category : 'accessing' }
LogosAgentProposal >> episodeProposals [

	^ episodeProposals

]

{ #category : 'accessing' }
LogosAgentProposal >> episodeProposals: anArray [
	episodeProposals := anArray

]

{ #category : 'protocol' }
LogosAgentProposal >> isEmpty [

	^ (characterProposals isEmpty and: [ episodeProposals isEmpty ])

]
