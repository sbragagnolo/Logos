"
I am the internal announcement of the Logos cast flow: when an episode is activated in the cast index, LogosCastView announces me carrying the episode and its book so the sheet view can load and edit it.
"
Class {
	#name : 'LogosEpisodeSelected',
	#superclass : 'PulsarAnnouncement',
	#instVars : [
		'episode',
		'book'
	],
	#category : 'Logos-Announcements',
	#package : 'Logos',
	#tag : 'Announcements'
}

{ #category : 'instance creation' }
LogosEpisodeSelected class >> on: aLogosEpisode [

	^ self on: aLogosEpisode book: nil

]

{ #category : 'instance creation' }
LogosEpisodeSelected class >> on: aLogosEpisode book: aLogosBook [

	^ self new
		episode: aLogosEpisode;
		book: aLogosBook;
		yourself

]

{ #category : 'accessing' }
LogosEpisodeSelected >> book [

	^ book

]

{ #category : 'accessing' }
LogosEpisodeSelected >> book: aLogosBook [
	book := aLogosBook

]

{ #category : 'accessing' }
LogosEpisodeSelected >> episode [

	^ episode

]

{ #category : 'accessing' }
LogosEpisodeSelected >> episode: aLogosEpisode [
	episode := aLogosEpisode

]
