"
I am a historical episode for the Logos model: a titled event with date, place, context and impact as Strings, and the characters that took part in me.
"
Class {
	#name : 'LogosEpisode',
	#superclass : 'Object',
	#instVars : [
		'title',
		'date',
		'place',
		'context',
		'impact',
		'participants',
		'narration'
	],
	#category : 'Logos-Model',
	#package : 'Logos',
	#tag : 'Model'
}

{ #category : 'instance creation' }
LogosEpisode class >> titled: aString [

	^ self new
		  title: aString;
		  yourself
]

{ #category : 'activation' }
LogosEpisode >> activateOn: aLogosCastView [
	"Let the cast view know this episode was selected, so the sheet side can load my values."

	aLogosCastView notifyEpisodeSelection: self

]

{ #category : 'adding' }
LogosEpisode >> addParticipant: aLogosCharacter [

	participants add: aLogosCharacter
]

{ #category : 'accessing' }
LogosEpisode >> context [

	^ context
]

{ #category : 'accessing' }
LogosEpisode >> context: aString [

	context := aString
]

{ #category : 'accessing' }
LogosEpisode >> date [

	^ date
]

{ #category : 'accessing' }
LogosEpisode >> date: aString [

	date := aString
]

{ #category : 'displaying' }
LogosEpisode >> displayName [
	"Answer the label a tree shows for me."

	^ title

]

{ #category : 'accessing' }
LogosEpisode >> impact [

	^ impact
]

{ #category : 'accessing' }
LogosEpisode >> impact: aString [

	impact := aString
]

{ #category : 'initialization' }
LogosEpisode >> initialize [

	super initialize.
	title := ''.
	date := ''.
	place := ''.
	context := ''.
	impact := ''.
	participants := OrderedCollection new.
	narration := ''

]

{ #category : 'accessing' }
LogosEpisode >> markdownContent [

	"The single markdown document of an episode is its narration."

	^ narration

]

{ #category : 'accessing' }
LogosEpisode >> markdownContent: aString [

	narration := aString

]

{ #category : 'accessing' }
LogosEpisode >> narration [

	^ narration

]

{ #category : 'accessing' }
LogosEpisode >> narration: aString [
	narration := aString

]

{ #category : 'accessing' }
LogosEpisode >> participants [

	^ participants
]

{ #category : 'saving' }
LogosEpisode >> persistUsing: aLogosBook [

	aLogosBook saveEpisode: self

]

{ #category : 'accessing' }
LogosEpisode >> place [

	^ place
]

{ #category : 'accessing' }
LogosEpisode >> place: aString [

	place := aString
]

{ #category : 'saving' }
LogosEpisode >> saveOn: aLogosBook [
	"Persist me through aLogosBook folder store."

	aLogosBook saveEpisode: self

]

{ #category : 'accessing' }
LogosEpisode >> title [

	^ title
]

{ #category : 'accessing' }
LogosEpisode >> title: aString [

	title := aString
]

{ #category : 'tree' }
LogosEpisode >> treeChildren [
	"An episode is a leaf in the cast tree."

	^ #(  )

]
