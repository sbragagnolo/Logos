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
		'participants'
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
	participants := OrderedCollection new
]

{ #category : 'accessing' }
LogosEpisode >> participants [

	^ participants
]

{ #category : 'accessing' }
LogosEpisode >> place [

	^ place
]

{ #category : 'accessing' }
LogosEpisode >> place: aString [

	place := aString
]

{ #category : 'accessing' }
LogosEpisode >> title [

	^ title
]

{ #category : 'accessing' }
LogosEpisode >> title: aString [

	title := aString
]
