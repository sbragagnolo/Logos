"
I am the sheet of a historical character for the Logos model: my name, my birth and death date and place (as Strings, because historical dates can be partial), the martial styles I practice and the masters I know.
"
Class {
	#name : 'LogosCharacter',
	#superclass : 'Object',
	#instVars : [
		'name',
		'birthDate',
		'birthPlace',
		'deathDate',
		'deathPlace',
		'styles',
		'knownMasters',
		'biography',
		'portraitUrl'
	],
	#category : 'Logos-Model',
	#package : 'Logos',
	#tag : 'Model'
}

{ #category : 'instance creation' }
LogosCharacter class >> named: aString [

	^ self new
		  name: aString;
		  yourself
]

{ #category : 'activation' }
LogosCharacter >> activateOn: aLogosCastView [
	"Let the cast view know this character was selected, so the sheet side can load my values."

	aLogosCastView notifyCharacterSelection: self

]

{ #category : 'adding' }
LogosCharacter >> addStyle: aString [

	styles add: aString
]

{ #category : 'accessing' }
LogosCharacter >> biography [

	^ biography

]

{ #category : 'accessing' }
LogosCharacter >> biography: aString [
	biography := aString

]

{ #category : 'accessing' }
LogosCharacter >> birthDate [

	^ birthDate
]

{ #category : 'accessing' }
LogosCharacter >> birthDate: aString [

	birthDate := aString
]

{ #category : 'accessing' }
LogosCharacter >> birthPlace [

	^ birthPlace
]

{ #category : 'accessing' }
LogosCharacter >> birthPlace: aString [

	birthPlace := aString
]

{ #category : 'accessing' }
LogosCharacter >> deathDate [

	^ deathDate
]

{ #category : 'accessing' }
LogosCharacter >> deathDate: aString [

	deathDate := aString
]

{ #category : 'accessing' }
LogosCharacter >> deathPlace [

	^ deathPlace
]

{ #category : 'accessing' }
LogosCharacter >> deathPlace: aString [

	deathPlace := aString
]

{ #category : 'accessing' }
LogosCharacter >> displayName [
	"The tree label marks deceased characters with a dagger."

	^ self isDead
		  ifTrue: [ name , ' †' ]
		  ifFalse: [ name ]
]

{ #category : 'accessing' }
LogosCharacter >> initialize [

	super initialize.
	name := ''.
	birthDate := ''.
	birthPlace := ''.
	deathDate := ''.
	deathPlace := ''.
	portraitUrl := ''.
	styles := OrderedCollection new.
	knownMasters := OrderedCollection new.
	biography := ''
]

{ #category : 'accessing' }
LogosCharacter >> isDead [
	"Answer whether my record carries a death date."

	^ deathDate notEmpty
]

{ #category : 'accessing' }
LogosCharacter >> knownMasters [

	^ knownMasters
]

{ #category : 'adding' }
LogosCharacter >> knowsMaster: aLogosCharacter [

	knownMasters add: aLogosCharacter
]

{ #category : 'accessing' }
LogosCharacter >> markdownContent [

	"The single markdown document of a character is its biography."

	^ biography

]

{ #category : 'accessing' }
LogosCharacter >> markdownContent: aString [

	biography := aString

]

{ #category : 'accessing' }
LogosCharacter >> name [

	^ name
]

{ #category : 'accessing' }
LogosCharacter >> name: aString [

	name := aString
]

{ #category : 'saving' }
LogosCharacter >> persistUsing: aLogosBook [

	aLogosBook saveCharacter: self

]

{ #category : 'accessing' }
LogosCharacter >> portraitUrl [

	^ portraitUrl
]

{ #category : 'accessing' }
LogosCharacter >> portraitUrl: aString [

	portraitUrl := aString
]

{ #category : 'printing' }
LogosCharacter >> printOn: aStream [

	aStream nextPutAll: name
]

{ #category : 'saving' }
LogosCharacter >> saveOn: aLogosBook [
	"Persist me through aLogosBook folder store."

	aLogosBook saveCharacter: self

]

{ #category : 'accessing' }
LogosCharacter >> styles [

	^ styles
]

{ #category : 'tree' }
LogosCharacter >> treeChildren [
	"A character is a leaf in the cast tree."

	^ #(  )

]
