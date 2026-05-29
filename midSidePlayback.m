
% Playback of audio file and introduce Mid/Side effect
% See https://www.mathworks.com/help/audio/gs/real-time-audio-in-matlab.html
%% Set the environment
isMATLABOnline = true;
% Background: MATLAB Online does not support audio streaming yet. Does
% switch it off as default for the MATLAB Expo workshop, but allow
% to switch it on if used on MATLAB Desktop

%% Setup audio file read 
frameLength = 2048;
fileReader = dsp.AudioFileReader(...
    fullfile(".", "data", "FunkyDrums-44p1-stereo-25secs.mp3"), ...
    "SamplesPerFrame", frameLength)

%% Setup audio output device
if ~isMATLABOnline
    deviceWriter = audioDeviceWriter(...
        "SampleRate", fileReader.SampleRate)
end

%% Setup scope
scope = timescope(...
    "SampleRate", fileReader.SampleRate, ...
    "TimeSpan", 2, ...
    "BufferLength", fileReader.SampleRate*2*2,...
    "YLimits", [-1, 1], ...
    "TimeSpanOverrunAction", "Scroll")

%% Setup simple GUI
fig = uifigure()
pn = uipanel(fig, "Title", "Sound-Width");
sl = uiknob(pn, "Limits", [0, 3], "Value", 1);

%% Do the processing
while (~isDone(fileReader))
    signal = fileReader();
    drawnow()
    [sndMid, sndSide] = leftright2midside(signal(:,1), signal(:,2));
    [sndLeft, sndRight] = midside2leftright(sndMid, sl.Value * sndSide);
    if ~isMATLABOnline
        deviceWriter([sndLeft, sndRight]);
    else
        pause(frameLength/fileReader.SampleRate);
    end
    scope(sndLeft, sndRight)
end

%% Clean up
close(fig)
release(fileReader)
release(scope)
if ~isMATLABOnline
    release(deviceWriter)
end
