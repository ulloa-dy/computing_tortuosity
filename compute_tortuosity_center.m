clc;
clear;
%% Read me
% you need black and white images of the slices you want to analyze. Do one
% vessel at a time. Vessel should be black and background white.

% Example output for images provided: 
% centerline tortuosity = 1.520489>> 

% Necessary add-ons: interparc
% Go to Matlab > Home > Add-Ons > Seach "Interparc" > download to matlab


%% Only edit here. No need to touch other sections %% 
inDir = "G:\Shared drives\George Lab\Daisy Ulloa\tortuosity\tortuosity files\blue_mask"; % change to folder with masks

%check images are in correct slice order. sometimes they rearrange
%incorrectly
images = dir(fullfile(inDir,'*.png')); % only change '*.png' to correct image type


num_points = 50; 

% distance between slices
v_scale = 5/36; % thickness / slices

% how many pixels = 1 unit of measure (micron)
p_scale = 3.55; % from scale bar on zstack

% how many pixels between each slice
scale = v_scale * p_scale; 
%% code block, do not need to touch %
xs = zeros(num_points,length(images));
ys = zeros(num_points,length(images));

bounds_x = zeros(num_points, length(images));
bounds_y = zeros(num_points, length(images));
for l = 1:length(images)
    [~,name]=fileparts(images(l).name);
    image_loc = strcat(inDir,'/', images(l).name); 
    % open images and binarize
    bw = imread(image_loc);
    if ndims(bw) > 2 
        bw = rgb2gray(bw);
    end
    bw = imbinarize(bw);

    nz = nnz(bw); %white pixels
    if nz > (numel(bw)-nz) %if background is white
        bw = ~bw;
    end
    bw = blur(bw);
    
    %find center of each slice
    bw = bwareafilt(bw, 1);
    s = regionprops(bw, 'Centroid');

    boundary = bwboundaries(bw);
    coords = boundary{1}; % Rows (y) and Columns (x)
    
    pts = interparc(num_points,coords(:, 2),coords(:, 1),'csape');

    bounds_x(:,l) = pts(:,1);
    bounds_y(:,l) = pts(:,2);

% Get the x and y coordinates
    centroid = s.Centroid;
    x = centroid(1);
    y = centroid(2);
    figure(1)
    imshow(bw);
    hold on;  
    plot(x,y, 'r.','MarkerSize', 10)
    hold off; 

    xs(:,l) = x;
    ys(:,l) = y;
end
zs = 1:1:length(images);
zs = zs * scale;
arc_dist = 0; 
for l = 2:length(images)
    arc_dist = arc_dist + sqrt((xs(1,l) - xs(1,l-1)).^2 + (ys(1,l) - ys(1,l-1)).^2 + (zs(1,l) - zs(1,l-1)).^2);
end
straight_dist = sqrt((xs(1,1) - xs(1,length(images))).^2 + (ys(1,1) - ys(1,length(images))).^2 + (zs(1,1) - zs(1,length(images))).^2);
%%
zs_sq = ones(num_points,1) .* zs; 

figure(2)
plot3(bounds_x,bounds_y, zs_sq, 'k-')
hold on;
plot3(xs,ys, zs, 'b-')
[m,n] = size(bw);
xlim([0 m]);
ylim([0 n]);
zlim([0 zs(1,end)]);

tort = arc_dist./straight_dist; 
fprintf("\n centerline tortuosity = %f", tort);