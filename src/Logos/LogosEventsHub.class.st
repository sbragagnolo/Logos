"
I am the singleton announcer hub of the Logos save and selection events. Integrations (like agent providers) subscribe to me; the views announce here so no view needs to know any subscriber.
"
Class {
	#name : 'LogosEventsHub',
	#superclass : 'Announcer',
	#classVars : [
		'Current'
	],
	#category : 'Logos-Announcements',
	#package : 'Logos',
	#tag : 'Announcements'
}

{ #category : 'instance creation' }
LogosEventsHub class >> current [

	^ Current ifNil: [ Current := self new ]
]

{ #category : 'testing' }
LogosEventsHub class >> reset [

	Current := nil
]
