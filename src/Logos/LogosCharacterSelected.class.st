"
I am the internal announcement of the Logos cast flow: when a character is activated in the cast index, LogosCastView announces me carrying the character and its book so the sheet view can load and edit it.
"
Class {
	#name : 'LogosCharacterSelected',
	#superclass : 'PulsarAnnouncement',
	#instVars : [
		'character',
		'book'
	],
	#category : 'Logos-Announcements',
	#package : 'Logos',
	#tag : 'Announcements'
}

{ #category : 'instance creation' }
LogosCharacterSelected class >> on: aLogosCharacter [

	^ self on: aLogosCharacter book: nil

]

{ #category : 'instance creation' }
LogosCharacterSelected class >> on: aLogosCharacter book: aLogosBook [

	^ self new
		character: aLogosCharacter;
		book: aLogosBook;
		yourself

]

{ #category : 'accessing' }
LogosCharacterSelected >> book [

	^ book

]

{ #category : 'accessing' }
LogosCharacterSelected >> book: aLogosBook [
	book := aLogosBook

]

{ #category : 'accessing' }
LogosCharacterSelected >> character [

	^ character

]

{ #category : 'accessing' }
LogosCharacterSelected >> character: aLogosCharacter [
	character := aLogosCharacter

]
