SELECT *
  FROM [PortfolioProject].[dbo].[NashvilleHousing]

  select * from [PortfolioProject].[dbo].[NashvilleHousing];

--STANDARDIZE date format
select SaleDate, CONVERT(Date, SaleDate) from [PortfolioProject].[dbo].[NashvilleHousing];

ALTER TABLE [PortfolioProject].[dbo].[NashvilleHousing]
ALTER COLUMN SaleDate DATE

--Populate Property Address data
/*since property address is missing for few columns but however if Parcel ID 
is same for two rows both of them will have same Proprty address so now we are doing self join to trieve data
*/

select a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, ISNULL(a.PropertyAddress, b.PropertyAddress)
from [PortfolioProject].[dbo].[NashvilleHousing] a 
join [PortfolioProject].[dbo].[NashvilleHousing] b
ON a.ParcelID = b.ParcelID
AND a.[UniqueID] <> b.[UniqueID]
where a.PropertyAddress is null;



Update a
SET PropertyAddress = ISNULL(a.PropertyAddress,b.PropertyAddress)
from [PortfolioProject].[dbo].[NashvilleHousing] a
join [PortfolioProject].[dbo].[NashvilleHousing] b
on a.ParcelID = b.ParcelID 
and a.[UniqueID] <> b.[UniqueID]
where  a.PropertyAddress IS NULL;

-- Breaking out PropertyAddress into individual columns(Address, City, State)

select PropertyAddress from PortfolioProject.dbo.NashvilleHousing;

SELECT SUBSTRING(PropertyAddress, 1 , CHARINDEX(',', PropertyAddress) - 1) as Address,
SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) +1, LEN(PropertyAddress)) as Address
FROM [PortfolioProject].[dbo].[NashvilleHousing];

ALTER Table [PortfolioProject].[dbo].[NashvilleHousing]
ADD PropertySplitAddress Nvarchar(255);

UPDATE [PortfolioProject].[dbo].[NashvilleHousing]
SET PropertySplitAddress = SUBSTRING(PropertyAddress, 1 , CHARINDEX(',', PropertyAddress) - 1);


ALTER Table [PortfolioProject].[dbo].[NashvilleHousing]
ADD PropertySplitCity Nvarchar(255);

UPDATE [PortfolioProject].[dbo].[NashvilleHousing]
SET PropertySplitCity = SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) +1, LEN(PropertyAddress));

SELECT * FROM PortfolioProject.dbo.NashvilleHousing;

-- Breaking out OwnerAddress into individual columns(Address, City, State)

select OwnerAddress from PortfolioProject.dbo.NashvilleHousing;

select 
PARSENAME(REPLACE(OwnerAddress,',' , '.'), 3) ,
PARSENAME(REPLACE(OwnerAddress,',' , '.'), 2),
PARSENAME(REPLACE(OwnerAddress,',' , '.'), 1)
from PortfolioProject.dbo.NashvilleHousing;


ALTER Table [PortfolioProject].[dbo].[NashvilleHousing]
ADD OwnerSplitAddress Nvarchar(255);

UPDATE [PortfolioProject].[dbo].[NashvilleHousing]
SET OwnerSplitAddress = PARSENAME(REPLACE(OwnerAddress,',' , '.'), 3) ;


ALTER Table [PortfolioProject].[dbo].[NashvilleHousing]
ADD OwnerSplitCity Nvarchar(255);

UPDATE [PortfolioProject].[dbo].[NashvilleHousing]
SET OwnerSplitCity = PARSENAME(REPLACE(OwnerAddress,',' , '.'), 2);


ALTER Table [PortfolioProject].[dbo].[NashvilleHousing]
ADD OwnerSplitState Nvarchar(255);

UPDATE [PortfolioProject].[dbo].[NashvilleHousing]
SET OwnerSplitState = PARSENAME(REPLACE(OwnerAddress,',' , '.'), 1);



SELECT * FROM PortfolioProject.dbo.NashvilleHousing;

-------------------------------------------------------
-- CHANGE Y & N TO Yes abd No in "Sold as Vacant" field

SELECT DISTINCT(SoldAsVacant), COUNT(SoldAsVacant)
FROM [PortfolioProject].[dbo].[NashvilleHousing]
GROUP BY SoldAsVacant
ORDER BY 2;

SELECT SoldAsVacant,
CASE WHEN SoldAsVacant = 'Y' THEN 'YES'
	 WHEN SoldAsVacant = 'N' THEN 'NO'
	 ELSE SoldAsVacant
END
FROM [PortfolioProject].[dbo].[NashvilleHousing];

UPDATE [PortfolioProject].[dbo].[NashvilleHousing]
SET SoldAsVacant = CASE WHEN SoldAsVacant = 'Y' THEN 'YES'
	 WHEN SoldAsVacant = 'N' THEN 'NO'
	 ELSE SoldAsVacant
END
FROM [PortfolioProject].[dbo].[NashvilleHousing];

------------------------------------------------------------
--REMOVE DUPLICATES
WITH RowNumCTE AS(
SELECT *,
	ROW_NUMBER() OVER(PARTITION BY ParcelID,
	PropertyAddress,
	SalePrice,
	SaleDate,
	LegalReference
	ORDER BY
	UniqueID) ROW_NUM
FROM [PortfolioProject].[dbo].[NashvilleHousing])

DELETE FROM RowNumCTE WHERE row_num > 1;

WITH RowNumCTE AS(
SELECT *,
	ROW_NUMBER() OVER(PARTITION BY ParcelID,
	PropertyAddress,
	SalePrice,
	SaleDate,
	LegalReference
	ORDER BY
	UniqueID) ROW_NUM
FROM [PortfolioProject].[dbo].[NashvilleHousing])

SELECT * FROM RowNumCTE WHERE row_num > 1;
------------------------------------------------------------------------
--- DELETE UNUSED COLUMNS
SELECT *
FROM [PortfolioProject].[dbo].[NashvilleHousing];

ALTER TABLE [PortfolioProject].[dbo].[NashvilleHousing]
DROP COLUMN OwnerAddress, TaxDistrict, PropertyAddress;

ALTER TABLE [PortfolioProject].[dbo].[NashvilleHousing]
DROP COLUMN SaleDate;