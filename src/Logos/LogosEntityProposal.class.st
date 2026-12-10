"
I am one agent suggestion for a single character or episode: create or update, the identifying name or title, a dictionary of scalar field changes (styles, participants and known masters resolve against the book) and an optional markdown text addition to append to the entity document.
"
Class {
	#name : 'LogosEntityProposal',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'mode',
		'name',
		'fields',
		'contentAddition'
	],
	#category : 'Logos-Agent',
	#package : 'Logos',
	#tag : 'Agent'
}

{ #category : 'instance creation' }
LogosEntityProposal class >> forDictionary: aDictionary kind: aSymbol [

	                                                                                     ^ self new
		                                                                                       kind: aSymbol;
		                                                                                       name:
			                                                                                       (self
				                                                                                        valueOf: #name
				                                                                                        in: aDictionary
				                                                                                        ifAbsent: [
					                                                                                        self
						                                                                                        valueOf: #title
						                                                                                        in: aDictionary
						                                                                                        ifAbsent: [ '' ] ]);
		                                                                                       mode:
			                                                                                       (self
				                                                                                        valueOf: #mode
				                                                                                        in: aDictionary
				                                                                                        ifAbsent: [ 'update' ]) asSymbol;
		                                                                                       fields:
			                                                                                       (self
				                                                                                        normalizeDictionary:
					                                                                                        (self
						                                                                                         valueOf: #fields
						                                                                                         in: aDictionary
						                                                                                         ifAbsent: [ Dictionary new ])
				                                                                                        orEmpty: nil);
		                                                                                       contentAddition:
			                                                                                       (self
				                                                                                        valueOf: #contentAddition
				                                                                                        in: aDictionary
				                                                                                        ifAbsent: [ nil ]);
		                                                                                       yourself
]

{ #category : 'helpers' }
LogosEntityProposal class >> normalizeDictionary: aDictionary orEmpty: ignoredArgument [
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
LogosEntityProposal class >> valueOf: aKeySymbol in: aDictionary ifAbsent: aBlock [
	                                                                                     "Answer the value stored under aKeySymbol (trying the symbol and then the string form of the key)."

	                                                                                     (aDictionary includesKey: aKeySymbol)
		                                                                                     ifTrue: [ ^ aDictionary at: aKeySymbol ].
	                                                                                     (aDictionary includesKey:
		                                                                                      aKeySymbol asString) ifTrue: [
		                                                                                     ^ aDictionary at: aKeySymbol asString ].
	                                                                                     ^ aBlock value
]

{ #category : 'applying' }
LogosEntityProposal >> addKnownMasters: aCollection to: anEntity book: aLogosBook [

	                                                                                     aCollection do: [ :eachMasterName |
			                                                                                     aLogosBook characters
				                                                                                     detect: [ :eachCharacter |
				                                                                                     eachCharacter name asLowercase
				                                                                                     = eachMasterName asString asLowercase ]
				                                                                                     ifFound: [ :eachMaster |
				                                                                                     anEntity knowsMaster: eachMaster ] ]
]

{ #category : 'applying' }
LogosEntityProposal >> addParticipants: aCollection to: anEntity book: aLogosBook [

	                                                                                     aCollection do: [ :eachParticipantName |
			                                                                                     aLogosBook characters
				                                                                                     detect: [ :eachCharacter |
				                                                                                     eachCharacter name asLowercase
				                                                                                     =
				                                                                                     eachParticipantName asString asLowercase ]
				                                                                                     ifFound: [ :eachCharacter |
				                                                                                     anEntity addParticipant: eachCharacter ] ]
]

{ #category : 'applying' }
LogosEntityProposal >> addStyles: aCollection to: anEntity [

	                                                                                     aCollection do: [ :eachStyle |
		                                                                                     anEntity addStyle: eachStyle asString ]
]

{ #category : 'applying' }
LogosEntityProposal >> appendContentAdditionTo: anEntity [

	contentAddition ifNil: [ ^ anEntity ].
	anEntity markdownContent: ((anEntity markdownContent ifNil: [ '' ]) , String cr , String cr , (contentAddition asString)).
	^ anEntity

]

{ #category : 'applying' }
LogosEntityProposal >> applyCreateOn: aLogosBook [

	| createdEntity |
	kind = #character
		ifTrue: [
			createdEntity := LogosCharacter named: self name.
			self applyFieldsOn: createdEntity book: aLogosBook.
			aLogosBook addCharacter: createdEntity ].
	kind = #episode
		ifTrue: [
			createdEntity := LogosEpisode titled: self name.
			self applyFieldsOn: createdEntity book: aLogosBook.
			aLogosBook addEpisode: createdEntity ].
	createdEntity
		ifNil: [ ^ #(  ) ].
	self appendContentAdditionTo: createdEntity.
	^ { createdEntity }

]

{ #category : 'applying' }
LogosEntityProposal >> applyFieldsOn: anEntity book: aLogosBook [

	                                                                                     fields ifNil: [ ^ anEntity ].
	                                                                                     fields keysAndValuesDo: [ :eachKey :eachValue |
			                                                                                     (#styles = eachKey and: [
				                                                                                      anEntity respondsTo: #addStyle: ])
				                                                                                     ifTrue: [
				                                                                                     self
					                                                                                     addStyles: (eachValue ifNil: [ #(  ) ])
					                                                                                     to: anEntity ].
			                                                                                     (#knownMasters = eachKey and: [
				                                                                                      anEntity respondsTo: #knowsMaster: ])
				                                                                                     ifTrue: [
				                                                                                     self
					                                                                                     addKnownMasters:
					                                                                                     (eachValue ifNil: [ #(  ) ])
					                                                                                     to: anEntity
					                                                                                     book: aLogosBook ].
			                                                                                     (#participants = eachKey and: [
				                                                                                      anEntity respondsTo: #addParticipant: ])
				                                                                                     ifTrue: [
				                                                                                     self
					                                                                                     addParticipants:
					                                                                                     (eachValue ifNil: [ #(  ) ])
					                                                                                     to: anEntity
					                                                                                     book: aLogosBook ].
			                                                                                     (#styles = eachKey or: [
				                                                                                      #knownMasters = eachKey or: [
					                                                                                      #participants = eachKey ] ]) ifFalse: [
					                                                                                     | setterSelector |
					                                                                                     setterSelector := (eachKey asString
					                                                                                                        , ':') asSymbol.
					                                                                                     (anEntity respondsTo: setterSelector)
						                                                                                     ifTrue: [
						                                                                                     anEntity
							                                                                                     perform: setterSelector
							                                                                                     with: eachValue asString ] ] ].
	                                                                                     ^ anEntity
]

{ #category : 'applying' }
LogosEntityProposal >> applyOn: aLogosBook [
	"Create or update one entity per this proposal and answer the touched entity or empty."

	^ self mode = #create
		ifTrue: [ self applyCreateOn: aLogosBook ]
		ifFalse: [ self mode = #update
			ifTrue: [ self applyUpdateOn: aLogosBook ]
			ifFalse: [ #(  ) ] ]

]

{ #category : 'applying' }
LogosEntityProposal >> applyUpdateOn: aLogosBook [

	| target |
	target := self resolveNamed: self name in: aLogosBook.
	target
		ifNil: [ ^ #(  ) ].
	self applyFieldsOn: target book: aLogosBook.
	self appendContentAdditionTo: target.
	^ { target }

]

{ #category : 'accessing' }
LogosEntityProposal >> contentAddition [

	^ contentAddition

]

{ #category : 'accessing' }
LogosEntityProposal >> contentAddition: aString [
	contentAddition := aString

]

{ #category : 'accessing' }
LogosEntityProposal >> fields [

	^ fields

]

{ #category : 'accessing' }
LogosEntityProposal >> fields: aDictionary [
	fields := aDictionary

]

{ #category : 'accessing' }
LogosEntityProposal >> kind [

	^ kind

]

{ #category : 'accessing' }
LogosEntityProposal >> kind: aSymbol [
	kind := aSymbol

]

{ #category : 'accessing' }
LogosEntityProposal >> mode [

	^ mode

]

{ #category : 'accessing' }
LogosEntityProposal >> mode: aSymbol [
	mode := aSymbol

]

{ #category : 'accessing' }
LogosEntityProposal >> name [

	^ name

]

{ #category : 'accessing' }
LogosEntityProposal >> name: aString [
	name := aString

]

{ #category : 'applying' }
LogosEntityProposal >> resolveNamed: aName in: aLogosBook [

	kind = #character
		ifTrue: [ ^ aLogosBook characters
			detect: [ :eachCharacter | (eachCharacter name asLowercase) = (aName asLowercase) ]
			ifNone: [ nil ] ].
	kind = #episode
		ifTrue: [ ^ aLogosBook episodes
			detect: [ :eachEpisode | (eachEpisode title asLowercase) = (aName asLowercase) ]
			ifNone: [ nil ] ].
	^ nil

]
