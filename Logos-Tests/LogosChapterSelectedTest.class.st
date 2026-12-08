"
I test the LogosChapterSelected announcement from the outside: it subclasses PulsarAnnouncement and carries the selected chapter.
"
Class {
	#name : 'LogosChapterSelectedTest',
	#superclass : 'TestCase',
	#category : 'Logos-Tests-View',
	#package : 'Logos-Tests',
	#tag : 'View'
}

{ #category : 'tests' }
LogosChapterSelectedTest >> testCarriesChapter [

	| chapter announcement |
	chapter := LogosChapter new title: 'La fundación de Wutan'.
	announcement := LogosChapterSelected on: chapter.
	self assert: announcement chapter == chapter
]

{ #category : 'tests' }
LogosChapterSelectedTest >> testIsAPulsarAnnouncement [

	self assert: LogosChapterSelected superclass equals: PulsarAnnouncement
]
